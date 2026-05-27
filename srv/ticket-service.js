const cds = require('@sap/cds');
const { SELECT, UPDATE, INSERT } = cds.ql;

module.exports = cds.service.impl(async function () {

    const { ServiceRequests, SLAConfig, Employees, Comments } = this.entities;

    // FILTER MY DATA - Show only tickets/assets belonging to logged-in user

    //Filter ServiceRequests for Employee role
    this.before('READ', ServiceRequests, (req) => {
        // Only filter for Employee role (not agents/managers)
        if (req.user.is('Employee') &&
            !req.user.is('ITAgent') &&
            !req.user.is('ITManager') &&
            !req.user.is('Administrator')) {

            // Get user ID from mock user config
            const userID = req.user.id;

            console.log('Employee filtering - User ID:', userID);

            // Only show tickets where user is Reporter OR AssignedTo
            if (userID) {
                req.query.where({ Reporter_ID: userID });
            }
        }
    });

    // Filter Comments for Employee role
    this.before('READ', Comments, (req) => {
        if (req.user.is('Employee') &&
            !req.user.is('ITAgent') &&
            !req.user.is('ITManager') &&
            !req.user.is('Administrator')) {

            const userID = req.user.id;

            if (userID) {
                // Only show comments on tickets where user is Reporter
                req.query.where({ 'ServiceRequest.Reporter_ID': userID });
            }
        }
    });

    this.before('CREATE', ServiceRequests, async (req) => {

        const data = req.data;

        // AUTO-SET REPORTER to logged-in user
        if (!data.Reporter_ID && req.user.id) {
            data.Reporter_ID = req.user.id;
            console.log('Auto-set Reporter to:', req.user.id);
        }

        // ... your existing validation code ...
        if (!data.Title) return req.error(400, 'Title is required');

        // Validate required fields
        if (!data.Title) return req.error(400, 'Title is required');
        if (!data.RequestType) return req.error(400, 'Request Type is required');

        //Set default priority if missing
        if (!data.Priority) data.Priority = 'Medium';

        //1. calculate SLA deadline
        const sla = await SELECT.one.from(SLAConfig).where({ Priority: data.Priority })

        if (sla) {
            const deadline = new Date()

            deadline.setHours(deadline.getHours() + sla.ResolutionHours)

            data.SLADeadline = deadline.toISOString()
        } else {
            //Fallback SLA if config missing
            console.warn(`No SLA config found for priority: ${data.Priority}`);
        }

        //2. auto assign ticket using round robin method
        const agents = await SELECT.from(Employees).where({ IsAgent: true }).orderBy('LastAssignedAt asc');

        if (agents.length > 0) {
            const selectedAgent = agents[0]

            //assign ticket
            data.AssignedTo_ID = selectedAgent.ID

            //update assignment timestamp
            await UPDATE(Employees).set({ LastAssignedAt: new Date().toISOString() }).where({ ID: selectedAgent.ID });
        } else {
            console.warn('No agents available for auto-assignment');
        }

        //default status
        data.Status = 'New'

        console.log('Ticket Auto Processed:', data)
    })

    //action assignticket
    this.on('assignTicket', ServiceRequests, async (req) => {
        //authorization check
        if (
            !req.user.is('ITAgent') &&
            !req.user.is('ITManager') &&
            !req.user.is('Administrator')
        ) {
            return req.reject(
                403,
                'Not authorized to assign tickets'
            )
        }

        const ticketID = req.params[0].ID
        const { agentID } = req.data;

        if (!agentID) {
            return req.error(400, 'Agent ID is required');
        }

        const ticket = await SELECT.one
            .from(ServiceRequests)
            .where({ ID: ticketID });

        if (!ticket) {
            return req.error(404, 'Ticket not found');
        }

        if (ticket.Status === 'Resolved' || ticket.Status === 'Closed') {
            return req.error(400, 'Cannot assign a resolved or closed ticket');
        }

        const agent = await SELECT.one
            .from(Employees)
            .where({ ID: agentID });

        if (!agent) {
            return req.error(404, 'Agent not found');
        }

        //Check employee is actually an agent
        if (!agent.IsAgent) {
            return req.error(400, 'Selected employee is not an agent');
        }

        await UPDATE(ServiceRequests).set({ AssignedTo_ID: agentID, Status: 'InProgress' }).where({ ID: ticketID });

        await UPDATE(Employees)
            .set({ LastAssignedAt: new Date().toISOString() })
            .where({ ID: agentID });

        req.notify('Ticket assigned successfully');

        return await SELECT.one.from(ServiceRequests).where({ ID: ticketID });
    })

    //action reslove ticket
    this.on('resolveTicket', ServiceRequests, async (req) => {
        //authorization check
        if (!req.user.is('ITAgent') && !req.user.is('ITManager') && !req.user.is('Administrator')) {
            return req.reject(403, 'Not authorized to resolve tickets');
        }

        const ticketID = req.params[0].ID
        const { resolution } = req.data

        if (!resolution) {
            return req.error(400, 'Resolution note is required');
        }

        const ticket = await SELECT.one
            .from(ServiceRequests)
            .where({ ID: ticketID });

        if (!ticket) {
            return req.error(404, 'Ticket not found');
        }

        if (ticket.Status === 'Resolved') {
            return req.error(400, 'Ticket is already resolved');
        }

        if (ticket.Status === 'Closed') {
            return req.error(400, 'Cannot resolve a closed ticket');
        }

        const resolvedTime = new Date();

        const createdTime = new Date(ticket.createdAt);
        const resolutionMs = resolvedTime - createdTime;
        const resolutionHours = Math.floor(resolutionMs / (1000 * 60 * 60));

        //Check SLA breach
        const breached = ticket.SLADeadline
            && resolvedTime > new Date(ticket.SLADeadline);

        await UPDATE(ServiceRequests)
            .set({
                Status: 'Resolved',
                ResolutionNote: resolution,
                ResolvedAt: resolvedTime.toISOString(),
                ResolutionTimeHours: resolutionHours,
                SLABreached: breached ? true : false
            })
            .where({ ID: ticketID });

        req.notify('Ticket resolved successfully');

        return await SELECT.one.from(ServiceRequests).where({ ID: ticketID });
    })

    //action escalate ticket
    this.on('escalateTicket', ServiceRequests, async (req) => {
        //authorization check
        if (
            !req.user.is('ITAgent') &&
            !req.user.is('ITManager') &&
            !req.user.is('Administrator')
        ) {
            return req.reject(
                403,
                'Not authorized to escalate tickets'
            )
        }

        const ticketID = req.params[0].ID
        const { reason } = req.data;

        if (!reason) {
            return req.error(400, 'Escalation reason is required');
        }

        const ticket = await SELECT.one
            .from(ServiceRequests)
            .where({ ID: ticketID });

        if (!ticket) {
            return req.error(404, 'Ticket not found');
        }

        if (ticket.Status === 'Escalated') {
            return req.error(400, 'Ticket is already escalated');
        }

        if (ticket.Status === 'Resolved' || ticket.Status === 'Closed') {
            return req.error(400, 'Cannot escalate a resolved or closed ticket');
        }

        //find senior agent
        const seniorAgent = await SELECT.one.from(Employees).where({ IsSenior: true });

        if (!seniorAgent) return req.error(404, 'No senior agent found');

        //reassign ticket
        await UPDATE(ServiceRequests).set({ Status: 'Escalated', AssignedTo_ID: seniorAgent.ID, ResolutionNote: reason }).where({ ID: ticketID })

        //add escalation comment
        await INSERT.into(Comments).entries({ ServiceRequest_ID: ticketID, Author_ID: seniorAgent.ID, CommentText: `Ticket escalated: ${reason}`, CreatedAt: new Date().toISOString() });

        //Update senior agent LastAssignedAt
        await UPDATE(Employees)
            .set({ LastAssignedAt: new Date().toISOString() })
            .where({ ID: seniorAgent.ID });

        req.notify('Ticket escalated successfully');

        return await SELECT.one.from(ServiceRequests).where({ ID: ticketID });
    })

    //get breachedSLAs
    // ─── UNBOUND ACTION: GET BREACHED SLAs ───────────────────────────────────

    this.on('getBreachedSLAs', async (req) => {

        //Authorization check
        if (
            !req.user.is('ITAgent') &&
            !req.user.is('ITManager') &&
            !req.user.is('Administrator')
        ) {
            return req.reject(403, 'Not authorized to access breached SLAs');
        }

        const now = new Date().toISOString();

        const breachedTickets = await SELECT
            .from(ServiceRequests)
            .where`SLADeadline < ${now} and Status != ${'Resolved'} and Status != ${'Closed'}`;

        console.log(`Found ${breachedTickets.length} breached SLA tickets`);

        if (breachedTickets.length === 0) {
            return 'No breached SLAs found! All tickets are within SLA.';
        }

        let message = `Found ${breachedTickets.length} Breached SLA Ticket(s):\n\n`;

        breachedTickets.forEach((ticket, index) => {
            const deadline = new Date(ticket.SLADeadline).toLocaleString();
            message += `${index + 1}. ${ticket.Title}\n`;
            message += `   Priority: ${ticket.Priority} | Status: ${ticket.Status}\n`;
            message += `   SLA Deadline: ${deadline}\n\n`;
        });

        return message;
    });

    this.after('UPDATE', ServiceRequests, async (data, req) => {
        if (data.Status === 'Resolved') {

            const ticket = await SELECT.one
                .from(ServiceRequests)
                .where({ ID: data.ID });

            if (!ticket) return;

            if (ticket.ResolvedAt) {
                console.log('Resolution already processed by resolveTicket action');
                return;
            }

            const resolvedTime = new Date();

            //calculate resolution time
            const createdTime = new Date(ticket.createdAt);
            const resolutionMs = resolvedTime - createdTime;
            const resolutionHours = Math.floor(
                resolutionMs / (1000 * 60 * 60)
            );

            //SLA breach check
            const breached = ticket.SLADeadline && resolvedTime > new Date(ticket.SLADeadline);

            await UPDATE(ServiceRequests)
                .set({
                    ResolvedAt: resolvedTime.toISOString(),
                    ResolutionTimeHours: resolutionHours,
                    SLABreached: breached ? true : false
                })
                .where({ ID: data.ID });

            console.log('Resolution analytics updated:', {
                ticketID: data.ID,
                resolutionHours,
                breached
            });
        }
    });

    // value help handlers for enum dropdowns

    this.on('READ', 'RequestTypeVH', () => [
        { code: 'Incident', name: 'Incident' },
        { code: 'Problem', name: 'Problem' },
        { code: 'ChangeRequest', name: 'Change Request' },
        { code: 'ServiceRequest', name: 'Service Request' }
    ]);

    this.on('READ', 'StatusVH', () => [
        { code: 'New', name: 'New' },
        { code: 'InProgress', name: 'In Progress' },
        { code: 'OnHold', name: 'On Hold' },
        { code: 'Escalated', name: 'Escalated' },
        { code: 'Resolved', name: 'Resolved' },
        { code: 'Closed', name: 'Closed' }
    ]);

    this.on('READ', 'PriorityVH', () => [
        { code: 'Critical', name: 'Critical' },
        { code: 'High', name: 'High' },
        { code: 'Medium', name: 'Medium' },
        { code: 'Low', name: 'Low' }
    ]);

    //REAL-TIME TICKET ANALYTICS
    this.on('READ', 'TicketAnalytics', async (req) => {
        const allTickets = await SELECT.from('itam.ServiceRequests');

        const now = new Date();
        const total = allTickets.length;
        const open = allTickets.filter(t =>
            ['New', 'InProgress', 'OnHold'].includes(t.Status)
        ).length;
        const resolved = allTickets.filter(t =>
            t.Status === 'Resolved'
        ).length;
        const breached = allTickets.filter(t =>
            t.SLABreached === true
        ).length;

        // Return single aggregated record
        return [{
            ID: 'kpi-current',
            TicketDate: now.toISOString().split('T')[0],
            TotalTickets: total,
            OpenTickets: open,
            ResolvedTickets: resolved,
            BreachedTickets: breached
        }];
    });

});