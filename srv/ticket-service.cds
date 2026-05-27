using {itam} from '../db/schema';

service TicketService @(requires: 'authenticated-user') {

    entity Employees       as projection on itam.Employees;

    @readonly
    entity Assets          as projection on itam.Assets;

    @restrict: [
        {
            grant: ['READ'],
            to   : [
                'Employee',
                'ITAgent',
                'ITManager',
                'Administrator'
            ]
        },
        {
            grant: ['CREATE'],
            to   : [
                'Employee',
                'ITAgent',
                'ITManager',
                'Administrator'
            ]
        },
        {
            grant: ['*'],
            to   : [
                'ITAgent',
                'ITManager',
                'Administrator'
            ]
        }
    ]
    @odata.draft.enabled
    entity ServiceRequests as projection on itam.ServiceRequests
        actions {

            action assignTicket(agentID: UUID)       returns ServiceRequests;

            action resolveTicket(resolution: String) returns ServiceRequests;

            action escalateTicket(reason: String)    returns ServiceRequests;

        }

    @restrict: [
        {
            grant: ['READ'],
            to   : [
                'Employee',
                'ITAgent',
                'ITManager',
                'Administrator'
            ]
        },
        {
            grant: ['CREATE'],
            to   : [
                'Employee',
                'ITAgent',
                'ITManager',
                'Administrator'
            ]
        },
        {
            grant: [
                'UPDATE',
                'DELETE'
            ],
            to   : [
                'ITAgent',
                'ITManager',
                'Administrator'
            ]
        }
    ]
    entity Comments        as projection on itam.Comments;

    entity SLAConfig       as projection on itam.SLAConfig;

    function getBreachedSLAs() returns array of ServiceRequests;

    // value help entities for enum dropdowns

    @readonly
    entity RequestTypeVH {
        key code : String;
            name : String;
    };

    @readonly
    entity StatusVH {
        key code : String;
            name : String;
    };

    @readonly
    entity PriorityVH {
        key code : String;
            name : String;
    };

    @readonly
    @Aggregation.ApplySupported                     : {
        Transformations: [
            'aggregate',
            'topcount',
            'bottomcount',
            'identity',
            'concat',
            'groupby',
            'filter',
            'expand',
            'top',
            'skip',
            'orderby',
            'search'
        ],
        Rollup         : #None
    }
    @Analytics.AggregatedProperty #totalTicketsCount: {
        Name                : 'totalTicketsCount',
        AggregationMethod   : 'sum',
        AggregatableProperty: TotalTickets
    }
    entity TicketAnalytics as projection on itam.TicketAnalytics;

}
