const cds = require('@sap/cds')

const { SELECT, UPDATE } = cds.ql;

module.exports = cds.service.impl(async function () {

    const { Assets, Employees } = this.entities;
    // BOUND ACTIONS - for Fiori UI buttons

    //BOUND: ASSIGN ASSET TO EMPLOYEE
    this.on('assignAssetToEmployee', 'Assets', async (req) => {

        // Authorization
        if (!req.user.is('ITManager') && !req.user.is('Administrator')) {
            return req.reject(403, 'Not authorized to assign assets');
        }

        const assetID = req.params[0].ID;
        const { employeeID } = req.data;

        if (!employeeID) return req.error(400, 'Employee ID is required');

        const asset = await SELECT.one.from(Assets).where({ ID: assetID });
        if (!asset) return req.error(404, 'Asset not found');

        if (asset.Status === 'Assigned') {
            return req.error(400, 'Asset is already assigned');
        }
        if (asset.Status === 'Retired') {
            return req.error(400, 'Cannot assign a retired asset');
        }
        if (asset.Status === 'UnderMaintenance') {
            return req.error(400, 'Cannot assign an asset under maintenance');
        }

        const employee = await SELECT.one.from(Employees).where({ ID: employeeID });
        if (!employee) return req.error(404, 'Employee not found');

        await UPDATE(Assets)
            .set({ AssignedTo_ID: employeeID, Status: 'Assigned' })
            .where({ ID: assetID });

        req.notify(`Asset ${asset.AssetTag} assigned to ${employee.Name}`);

        return await SELECT.one.from(Assets).where({ ID: assetID });
    });

    this.on('returnAssetAction', 'Assets', async (req) => {

        // Authorization
        if (!req.user.is('ITManager') && !req.user.is('Administrator')) {
            return req.reject(403, 'Not authorized to return assets');
        }

        const assetID = req.params[0].ID;

        const asset = await SELECT.one.from(Assets).where({ ID: assetID });
        if (!asset) return req.error(404, 'Asset not found');

        if (asset.Status !== 'Assigned') {
            return req.error(400, 'Asset is not currently assigned');
        }

        await UPDATE(Assets)
            .set({ AssignedTo_ID: null, Status: 'Available' })
            .where({ ID: assetID });

        req.notify(`Asset ${asset.AssetTag} returned successfully`);

        return await SELECT.one.from(Assets).where({ ID: assetID });
    });

    //action assign asset
    this.on('assignAsset', async (req) => {
        //authorization check
        if (
            !req.user.is('ITManager') &&
            !req.user.is('Administrator')
        ) {
            return req.reject(
                403,
                'Not authorized to assign assets'
            )
        }

        const { assetID, employeeID } = req.data

        if (!assetID) return req.error(400, 'Asset ID is required');
        if (!employeeID) return req.error(400, 'Employee ID is required');

        //check asset exists
        const asset = await SELECT.one.from(Assets).where({ ID: assetID });

        if (!asset) return req.error(404, 'Asset not found');

        //check already assigneed
        if (asset.Status === 'Assigned') return req.error(400, 'Asset already assigned');

        if (asset.Status === 'Retired') {
            return req.error(400, 'Cannot assign a retired asset');
        }

        if (asset.Status === 'UnderMaintenance') {
            return req.error(400, 'Cannot assign an asset that is under maintenance');
        }

        const employee = await SELECT.one
            .from(Employees)
            .where({ ID: employeeID });

        if (!employee) return req.error(404, 'Employee not found');

        //Update asset
        await UPDATE(Assets).set({ AssignedTo_ID: employeeID, Status: 'Assigned' }).where({ ID: assetID });

        console.log(`Asset ${asset.AssetTag} assigned to employee ${employee.Name}`);

        return 'Asset assigned successfully';
    })

    //action return asset
    this.on('returnAsset', async (req) => {
        //authorization check
        if (
            !req.user.is('ITManager') &&
            !req.user.is('Administrator')
        ) {
            return req.reject(
                403,
                'Not authorized to return assets'
            )
        }

        const { assetID } = req.data;

        if (!assetID) return req.error(400, 'Asset ID is required');

        //Check asset exists
        const asset = await SELECT.one.from(Assets).where({ ID: assetID });

        if (!asset) return req.error(404, 'Asset not found');

        //Check asset is actually assigned
        if (asset.Status !== 'Assigned') {
            return req.error(400, 'Asset is not currently assigned');
        }

        await UPDATE(Assets).set({ AssignedTo_ID: null, Status: 'Available' }).where({ ID: assetID });

        console.log(`Asset ${asset.AssetTag} returned successfully`);

        return 'Asset returned successfully';
    })

    //function get assets by employee
    this.on('getAssetsByEmployee', async (req) => {
        const { employeeID } = req.data;

        if (!employeeID) return req.error(400, 'Employee ID is required');

        const employee = await SELECT.one
            .from(Employees)
            .where({ ID: employeeID });

        if (!employee) return req.error(404, 'Employee not found');

        const assets = await SELECT
            .from(Assets)
            .where({ AssignedTo_ID: employeeID });

        console.log(`Found ${assets.length} assets for employee ${employee.Name}`);

        return assets;
    })

    this.on('READ', 'AssetTypeVH', () => [
        { code: 'Hardware', name: 'Hardware' },
        { code: 'Software', name: 'Software' },
        { code: 'Peripheral', name: 'Peripheral' },
        { code: 'Network', name: 'Network' }
    ]);

    this.on('READ', 'AssetStatusVH', () => [
        { code: 'Available', name: 'Available' },
        { code: 'Assigned', name: 'Assigned' },
        { code: 'UnderMaintenance', name: 'Under Maintenance' },
        { code: 'Retired', name: 'Retired' }
    ]);

    this.on('READ', 'BrandVH', async () => {
        // Get unique brands from Assets
        const brands = await SELECT.distinct
            .from('itam.Assets')
            .columns('Brand');

        return brands
            .filter(b => b.Brand)
            .map(b => ({
                code: b.Brand,
                name: b.Brand
            }));
    });

    // ─── KPI FUNCTION FOR AGENT DASHBOARD ────────────────────────────────
    this.on('getSLAKPIs', async (req) => {
        const { ServiceRequests } = this.entities;
        const now = new Date();
        const twoHoursLater = new Date(now.getTime() + 2 * 60 * 60 * 1000);

        const allTickets = await SELECT.from(ServiceRequests);

        const breached = allTickets.filter(t =>
            t.SLADeadline && new Date(t.SLADeadline) < now &&
            t.Status !== 'Resolved' && t.Status !== 'Closed'
        );
        const nearBreach = allTickets.filter(t =>
            t.SLADeadline &&
            new Date(t.SLADeadline) > now &&
            new Date(t.SLADeadline) < twoHoursLater &&
            t.Status !== 'Resolved' && t.Status !== 'Closed'
        );
        const resolvedOnTime = allTickets.filter(t =>
            t.Status === 'Resolved' && t.SLABreached === false
        );

        const breachPct = allTickets.length > 0
            ? ((breached.length / allTickets.length) * 100).toFixed(2)
            : '0';

        return {
            totalTickets: allTickets.length,
            breachedTickets: breached.length,
            nearBreachTickets: nearBreach.length,
            resolvedOnTime: resolvedOnTime.length,
            breachPercentage: breachPct + '%'
        };
    });

    // ─── VH HANDLERS FOR TICKETS ─────────────────────────────────────────
    this.on('READ', 'TicketStatusVH', () => [
        { code: 'New', name: 'New' },
        { code: 'InProgress', name: 'In Progress' },
        { code: 'OnHold', name: 'On Hold' },
        { code: 'Escalated', name: 'Escalated' },
        { code: 'Resolved', name: 'Resolved' },
        { code: 'Closed', name: 'Closed' }
    ]);

    this.on('READ', 'TicketPriorityVH', () => [
        { code: 'Critical', name: 'Critical' },
        { code: 'High', name: 'High' },
        { code: 'Medium', name: 'Medium' },
        { code: 'Low', name: 'Low' }
    ]);

    // ─── REAL-TIME TICKET ANALYTICS ─────────────────────────────────
    this.on('READ', 'TicketAnalytics', async (req) => {
        try {
            const allTickets = await SELECT.from('itam.ServiceRequests');

            console.log('Total tickets found:', allTickets.length);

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

            const result = [{
                ID: cds.utils.uuid(),
                TicketDate: now.toISOString().split('T')[0],
                TotalTickets: total,
                OpenTickets: open,
                ResolvedTickets: resolved,
                BreachedTickets: breached
            }];

            console.log('TicketAnalytics returning:', result);
            return result;
        } catch (e) {
            console.error('TicketAnalytics error:', e);
            return [];
        }
    });

    // ─── CALCULATE SLA COUNTDOWN TEXT ────────────────────────────────────────

    this.after('READ', 'ServiceRequests', (results) => {
        if (!results) return;

        const rows = Array.isArray(results) ? results : [results];
        const now = new Date();

        rows.forEach(ticket => {
            if (!ticket.SLADeadline) {
                ticket.SLARemaining = 'No SLA';
                return;
            }

            if (ticket.Status === 'Resolved') {
                ticket.SLARemaining = '✅ Resolved';
                return;
            }
            if (ticket.Status === 'Closed') {
                ticket.SLARemaining = '🔒 Closed';
                return;
            }

            const deadline = new Date(ticket.SLADeadline);
            const diffMs = deadline - now;
            const diffHours = Math.floor(Math.abs(diffMs) / (1000 * 60 * 60));
            const diffDays = Math.floor(diffHours / 24);
            const remainingHours = diffHours % 24;

            if (diffMs < 0) {
                if (diffDays > 0) {
                    ticket.SLARemaining = `🚨 Expired ${diffDays}d ${remainingHours}h ago`;
                } else {
                    ticket.SLARemaining = `🚨 Expired ${diffHours}h ago`;
                }
            } else {
                if (diffDays > 0) {
                    ticket.SLARemaining = `⏰ ${diffDays}d ${remainingHours}h left`;
                } else if (diffHours > 2) {
                    ticket.SLARemaining = `⏰ ${diffHours}h left`;
                } else {
                    const diffMinutes = Math.floor(diffMs / (1000 * 60));
                    ticket.SLARemaining = `⚠️ ${diffMinutes}m left - Urgent!`;
                }
            }
        });
    });

    // ═══════════════════════════════════════════════════════════════════════════
    // TICKET ACTIONS - Available in Agent Dashboard
    // ═══════════════════════════════════════════════════════════════════════════

    const { ServiceRequests, Comments } = this.entities;

    // ─── ACTION: ASSIGN TICKET ────────────────────────────────────────
    this.on('assignTicket', 'ServiceRequests', async (req) => {

        if (!req.user.is('ITAgent') && !req.user.is('ITManager') && !req.user.is('Administrator')) {
            return req.reject(403, 'Not authorized to assign tickets');
        }

        const ticketID = req.params[0].ID;
        const { agentID } = req.data;

        if (!agentID) return req.error(400, 'Agent ID is required');

        const ticket = await SELECT.one.from(ServiceRequests).where({ ID: ticketID });
        if (!ticket) return req.error(404, 'Ticket not found');

        if (ticket.Status === 'Resolved' || ticket.Status === 'Closed') {
            return req.error(400, 'Cannot assign a resolved or closed ticket');
        }

        const agent = await SELECT.one.from(Employees).where({ ID: agentID });
        if (!agent) return req.error(404, 'Agent not found');
        if (!agent.IsAgent) return req.error(400, 'Selected employee is not an agent');

        await UPDATE(ServiceRequests).set({ AssignedTo_ID: agentID, Status: 'InProgress' }).where({ ID: ticketID });
        await UPDATE(Employees).set({ LastAssignedAt: new Date().toISOString() }).where({ ID: agentID });

        req.notify('Ticket assigned successfully');
        return await SELECT.one.from(ServiceRequests).where({ ID: ticketID });
    });

    // ─── ACTION: RESOLVE TICKET ───────────────────────────────────────
    this.on('resolveTicket', 'ServiceRequests', async (req) => {

        if (!req.user.is('ITAgent') && !req.user.is('ITManager') && !req.user.is('Administrator')) {
            return req.reject(403, 'Not authorized to resolve tickets');
        }

        const ticketID = req.params[0].ID;
        const { resolution } = req.data;

        if (!resolution) return req.error(400, 'Resolution note is required');

        const ticket = await SELECT.one.from(ServiceRequests).where({ ID: ticketID });
        if (!ticket) return req.error(404, 'Ticket not found');
        if (ticket.Status === 'Resolved') return req.error(400, 'Ticket is already resolved');
        if (ticket.Status === 'Closed') return req.error(400, 'Cannot resolve a closed ticket');

        const resolvedTime = new Date();
        const createdTime = new Date(ticket.createdAt);
        const resolutionMs = resolvedTime - createdTime;
        const resolutionHours = Math.floor(resolutionMs / (1000 * 60 * 60));
        const breached = ticket.SLADeadline && resolvedTime > new Date(ticket.SLADeadline);

        await UPDATE(ServiceRequests).set({
            Status: 'Resolved',
            ResolutionNote: resolution,
            ResolvedAt: resolvedTime.toISOString(),
            ResolutionTimeHours: resolutionHours,
            SLABreached: breached ? true : false
        }).where({ ID: ticketID });

        req.notify('Ticket resolved successfully');
        return await SELECT.one.from(ServiceRequests).where({ ID: ticketID });
    });

    // ─── ACTION: ESCALATE TICKET ──────────────────────────────────────
    this.on('escalateTicket', 'ServiceRequests', async (req) => {

        if (!req.user.is('ITAgent') && !req.user.is('ITManager') && !req.user.is('Administrator')) {
            return req.reject(403, 'Not authorized to escalate tickets');
        }

        const ticketID = req.params[0].ID;
        const { reason } = req.data;

        if (!reason) return req.error(400, 'Escalation reason is required');

        const ticket = await SELECT.one.from(ServiceRequests).where({ ID: ticketID });
        if (!ticket) return req.error(404, 'Ticket not found');
        if (ticket.Status === 'Escalated') return req.error(400, 'Ticket is already escalated');
        if (ticket.Status === 'Resolved' || ticket.Status === 'Closed') {
            return req.error(400, 'Cannot escalate a resolved or closed ticket');
        }

        const seniorAgent = await SELECT.one.from(Employees).where({ IsSenior: true });
        if (!seniorAgent) return req.error(404, 'No senior agent found');

        await UPDATE(ServiceRequests).set({
            Status: 'Escalated',
            AssignedTo_ID: seniorAgent.ID,
            ResolutionNote: reason
        }).where({ ID: ticketID });

        await INSERT.into('itam.Comments').entries({
            ServiceRequest_ID: ticketID,
            Author_ID: seniorAgent.ID,
            CommentText: `Ticket escalated: ${reason}`,
            CreatedAt: new Date().toISOString()
        });

        await UPDATE(Employees).set({ LastAssignedAt: new Date().toISOString() }).where({ ID: seniorAgent.ID });

        req.notify('Ticket escalated successfully');
        return await SELECT.one.from(ServiceRequests).where({ ID: ticketID });
    });

})