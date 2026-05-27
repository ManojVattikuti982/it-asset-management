using AssetService as service from '../../srv/asset-service';

// ASSETS - MAIN ANNOTATIONS

annotate service.Assets with @(

    UI.HeaderInfo                   : {
        TypeName      : 'Asset',
        TypeNamePlural: 'Assets',
        Title         : {Value: Name},
        Description   : {Value: AssetTag},
        ImageUrl      : 'sap-icon://it-host'
    },

    UI.HeaderFacets                 : [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'TypeHeaderFacet',
            Target: '@UI.FieldGroup#TypeHeader'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'StatusHeaderFacet',
            Target: '@UI.FieldGroup#StatusHeader'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'AssignedHeaderFacet',
            Target: '@UI.FieldGroup#AssignedHeader'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'WarrantyHeaderFacet',
            Target: '@UI.FieldGroup#WarrantyHeader'
        }
    ],

    UI.FieldGroup #TypeHeader       : {Data: [{
        $Type: 'UI.DataField',
        Label: 'Asset Type',
        Value: AssetType
    }]},
    UI.FieldGroup #StatusHeader     : {Data: [{
        $Type      : 'UI.DataField',
        Label      : 'Status',
        Value      : Status,
        Criticality: Status_criticality
    }]},
    UI.FieldGroup #AssignedHeader   : {Data: [{
        $Type: 'UI.DataField',
        Label: 'Assigned To',
        Value: AssignedTo.Name
    }]},
    UI.FieldGroup #WarrantyHeader   : {Data: [{
        $Type: 'UI.DataField',
        Label: 'Warranty Expiry',
        Value: WarrantyExpiry
    }]},

    UI.LineItem                     : [
        {
            $Type: 'UI.DataField',
            Label: 'Asset Tag',
            Value: AssetTag
        },
        {
            $Type: 'UI.DataField',
            Label: 'Type',
            Value: AssetType
        },
        {
            $Type: 'UI.DataField',
            Label: 'Name',
            Value: Name
        },
        {
            $Type: 'UI.DataField',
            Label: 'Brand',
            Value: Brand
        },
        {
            $Type: 'UI.DataField',
            Label: 'Model',
            Value: Model
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'Status',
            Value      : Status,
            Criticality: Status_criticality
        },
        {
            $Type: 'UI.DataField',
            Label: 'Assigned To',
            Value: AssignedTo.Name
        },
        {
            $Type: 'UI.DataField',
            Label: 'Warranty Expiry',
            Value: WarrantyExpiry
        },
        {
            $Type : 'UI.DataFieldForAction',
            Label : 'Assign Asset',
            Action: 'AssetService.assignAssetToEmployee'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Label : 'Return Asset',
            Action: 'AssetService.returnAssetAction'
        }
    ],

    UI.SelectionFields              : [
        AssetType,
        Status,
        Brand
    ],

    UI.Facets                       : [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'AssetDetailsFacet',
            Label : 'Asset Details',
            Target: '@UI.FieldGroup#AssetDetails'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'AssignmentDetailsFacet',
            Label : 'Assignment Details',
            Target: '@UI.FieldGroup#AssignmentDetails'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'WarrantyFacet',
            Label : 'Warranty Information',
            Target: '@UI.FieldGroup#WarrantyInfo'
        }
    ],

    UI.FieldGroup #AssetDetails     : {Data: [
        {
            $Type: 'UI.DataField',
            Label: 'Asset Tag',
            Value: AssetTag
        },
        {
            $Type: 'UI.DataField',
            Label: 'Asset Type',
            Value: AssetType
        },
        {
            $Type: 'UI.DataField',
            Label: 'Name',
            Value: Name
        },
        {
            $Type: 'UI.DataField',
            Label: 'Brand',
            Value: Brand
        },
        {
            $Type: 'UI.DataField',
            Label: 'Model',
            Value: Model
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'Status',
            Value      : Status,
            Criticality: Status_criticality
        }
    ]},

    UI.FieldGroup #AssignmentDetails: {Data: [
        {
            $Type: 'UI.DataField',
            Label: 'Assigned To',
            Value: AssignedTo.Name
        },
        {
            $Type: 'UI.DataField',
            Label: 'Employee Email',
            Value: AssignedTo.Email
        },
        {
            $Type: 'UI.DataField',
            Label: 'Department',
            Value: AssignedTo.Department
        },
        {
            $Type: 'UI.DataField',
            Label: 'Location',
            Value: AssignedTo.Location
        }
    ]},

    UI.FieldGroup #WarrantyInfo     : {Data: [
        {
            $Type: 'UI.DataField',
            Label: 'Purchase Date',
            Value: PurchaseDate
        },
        {
            $Type: 'UI.DataField',
            Label: 'Warranty Expiry',
            Value: WarrantyExpiry
        }
    ]},

    UI.Identification               : [
        {
            $Type        : 'UI.DataFieldForAction',
            Label        : 'Assign Asset',
            Action       : 'AssetService.assignAssetToEmployee',
            ![@UI.Hidden]: {$edmJson: {$If: [
                {$Or: [
                    {$Eq: [
                        {$Path: 'Status'},
                        'Assigned'
                    ]},
                    {$Eq: [
                        {$Path: 'Status'},
                        'Retired'
                    ]},
                    {$Eq: [
                        {$Path: 'Status'},
                        'UnderMaintenance'
                    ]}
                ]},
                true,
                false
            ]}}
        },
        {
            $Type        : 'UI.DataFieldForAction',
            Label        : 'Return Asset',
            Action       : 'AssetService.returnAssetAction',
            ![@UI.Hidden]: {$edmJson: {$If: [
                {$Eq: [
                    {$Path: 'Status'},
                    'Assigned'
                ]},
                false,
                true
            ]}}
        }
    ]
);

// VALUE HELP FOR ASSET ENUMS

annotate service.Assets with {
    AssetType      @(
        Common.Label                   : 'Asset Type',
        Common.ValueList               : {
            CollectionPath: 'AssetTypeVH',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: AssetType,
                ValueListProperty: 'code'
            }]
        },
        Common.ValueListWithFixedValues: true
    );
    Status         @(
        Common.Label                   : 'Status',
        Common.ValueList               : {
            CollectionPath: 'AssetStatusVH',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: Status,
                ValueListProperty: 'code'
            }]
        },
        Common.ValueListWithFixedValues: true
    );
    Brand          @(
        Common.Label                   : 'Brand',
        Common.ValueList               : {
            CollectionPath: 'BrandVH',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: Brand,
                ValueListProperty: 'code'
            }]
        },
        Common.ValueListWithFixedValues: true
    );
    AssetTag       @(Common.Label: 'Asset Tag');
    Name           @(Common.Label: 'Asset Name');
    Model          @(Common.Label: 'Model');
    PurchaseDate   @(Common.Label: 'Purchase Date');
    WarrantyExpiry @(Common.Label: 'Warranty Expiry');
};

annotate service.Assets with {
    AssignedTo @Common.ValueList: {
        CollectionPath: 'Employees',
        Parameters    : [
            {
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: AssignedTo_ID,
                ValueListProperty: 'ID'
            },
            {
                $Type            : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty: 'Name'
            },
            {
                $Type            : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty: 'Email'
            },
            {
                $Type            : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty: 'Department'
            }
        ]
    }
};

annotate AssetService.Assets with actions {
    assignAssetToEmployee(employeeID @(
        Common.Label    : 'Select Employee',
        Common.ValueList: {
            CollectionPath: 'Employees',
            Parameters    : [
                {
                    $Type            : 'Common.ValueListParameterInOut',
                    LocalDataProperty: employeeID,
                    ValueListProperty: 'ID'
                },
                {
                    $Type            : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'Name'
                },
                {
                    $Type            : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'Email'
                },
                {
                    $Type            : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'Department'
                }
            ]
        }
    ) )
};

// SERVICE REQUESTS (TICKETS) - AGENT DASHBOARD VIEW

annotate service.ServiceRequests with @(

    UI.HeaderInfo                                    : {
        TypeName      : 'Ticket',
        TypeNamePlural: 'Assigned Tickets',
        Title         : {Value: Title},
        Description   : {Value: RequestType},
        ImageUrl      : 'sap-icon://alert'
    },

    UI.SelectionPresentationVariant #AllTickets      : {
        Text               : '📋 All Tickets',
        PresentationVariant: {
            SortOrder     : [{
                Property  : SLADeadline,
                Descending: false
            }],
            Visualizations: ['@UI.LineItem']
        },
        SelectionVariant   : {SelectOptions: []}
    },

    UI.SelectionPresentationVariant #BreachedSLAs    : {
        Text               : '🚨 Breached SLAs',
        PresentationVariant: {
            SortOrder     : [{
                Property  : SLADeadline,
                Descending: false
            }],
            Visualizations: ['@UI.LineItem']
        },
        SelectionVariant   : {SelectOptions: [{
            PropertyName: SLABreached,
            Ranges      : [{
                Sign  : #I,
                Option: #EQ,
                Low   : true
            }]
        }]}
    },

    UI.SelectionPresentationVariant #OpenTickets     : {
        Text               : '⏰ Open Tickets',
        PresentationVariant: {
            SortOrder     : [{
                Property  : SLADeadline,
                Descending: false
            }],
            Visualizations: ['@UI.LineItem']
        },
        SelectionVariant   : {SelectOptions: [{
            PropertyName: Status,
            Ranges      : [
                {
                    Sign  : #I,
                    Option: #EQ,
                    Low   : 'New'
                },
                {
                    Sign  : #I,
                    Option: #EQ,
                    Low   : 'InProgress'
                },
                {
                    Sign  : #I,
                    Option: #EQ,
                    Low   : 'OnHold'
                }
            ]
        }]}
    },

    UI.SelectionPresentationVariant #EscalatedTickets: {
        Text               : '⚠️ Escalated',
        PresentationVariant: {
            SortOrder     : [{
                Property  : Priority,
                Descending: false
            }],
            Visualizations: ['@UI.LineItem']
        },
        SelectionVariant   : {SelectOptions: [{
            PropertyName: Status,
            Ranges      : [{
                Sign  : #I,
                Option: #EQ,
                Low   : 'Escalated'
            }]
        }]}
    },

    UI.SelectionPresentationVariant #CriticalHigh    : {
        Text               : '🔥 Critical & High',
        PresentationVariant: {
            SortOrder     : [{
                Property  : Priority,
                Descending: false
            }],
            Visualizations: ['@UI.LineItem']
        },
        SelectionVariant   : {SelectOptions: [{
            PropertyName: Priority,
            Ranges      : [
                {
                    Sign  : #I,
                    Option: #EQ,
                    Low   : 'Critical'
                },
                {
                    Sign  : #I,
                    Option: #EQ,
                    Low   : 'High'
                }
            ]
        }]}
    },

    // LIST COLUMNS WITH ACTION BUTTONS 
    UI.LineItem                                      : [
        {
            $Type: 'UI.DataField',
            Label: 'Title',
            Value: Title
        },
        {
            $Type: 'UI.DataField',
            Label: 'Type',
            Value: RequestType
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'Priority',
            Value      : Priority,
            Criticality: Priority_criticality
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'Status',
            Value      : Status,
            Criticality: Status_criticality
        },
        {
            $Type: 'UI.DataField',
            Label: 'Reporter',
            Value: Reporter.Name
        },
        {
            $Type: 'UI.DataField',
            Label: 'Assigned To',
            Value: AssignedTo.Name
        },
        {
            $Type: 'UI.DataField',
            Label: 'SLA Deadline',
            Value: SLADeadline
        },
        {
            $Type: 'UI.DataField',
            Label: '⏱️ SLA Countdown',
            Value: SLARemaining
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'Breached',
            Value      : SLABreached,
            Criticality: SLABreached_criticality
        },
        {
            $Type: 'UI.DataField',
            Label: 'Resolved At',
            Value: ResolvedAt
        },

        // TOOLBAR ACTION BUTTONS
        {
            $Type : 'UI.DataFieldForAction',
            Label : 'Assign Ticket',
            Action: 'AssetService.assignTicket'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Label : 'Resolve Ticket',
            Action: 'AssetService.resolveTicket'
        },
        {
            $Type : 'UI.DataFieldForAction',
            Label : 'Escalate Ticket',
            Action: 'AssetService.escalateTicket'
        }
    ],

    UI.SelectionFields                               : [
        Status,
        Priority,
        SLABreached,
        RequestType
    ],

    UI.HeaderFacets                                  : [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'PriorityHdr',
            Target: '@UI.FieldGroup#PriorityHdr'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'StatusHdr',
            Target: '@UI.FieldGroup#StatusHdr'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'SLAHdr',
            Target: '@UI.FieldGroup#SLAHdr'
        }
    ],

    UI.FieldGroup #PriorityHdr                       : {Data: [{
        $Type      : 'UI.DataField',
        Label      : 'Priority',
        Value      : Priority,
        Criticality: Priority_criticality
    }]},
    UI.FieldGroup #StatusHdr                         : {Data: [{
        $Type      : 'UI.DataField',
        Label      : 'Status',
        Value      : Status,
        Criticality: Status_criticality
    }]},
    UI.FieldGroup #SLAHdr                            : {Data: [
        {
            $Type: 'UI.DataField',
            Label: 'SLA Deadline',
            Value: SLADeadline
        },
        {
            $Type: 'UI.DataField',
            Label: '⏱️ Countdown',
            Value: SLARemaining
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'Breached',
            Value      : SLABreached,
            Criticality: SLABreached_criticality
        }
    ]},

    UI.Facets                                        : [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'GenInfo',
            Label : 'General Info',
            Target: '@UI.FieldGroup#GenInfo'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'Assigned',
            Label : 'Assignment',
            Target: '@UI.FieldGroup#Assigned'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'SLAInfo',
            Label : 'SLA & Resolution',
            Target: '@UI.FieldGroup#SLAInfo'
        }
    ],

    UI.FieldGroup #GenInfo                           : {Data: [
        {
            $Type: 'UI.DataField',
            Label: 'Title',
            Value: Title
        },
        {
            $Type: 'UI.DataField',
            Label: 'Type',
            Value: RequestType
        },
        {
            $Type: 'UI.DataField',
            Label: 'Description',
            Value: Description
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'Priority',
            Value      : Priority,
            Criticality: Priority_criticality
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'Status',
            Value      : Status,
            Criticality: Status_criticality
        }
    ]},

    UI.FieldGroup #Assigned                          : {Data: [
        {
            $Type: 'UI.DataField',
            Label: 'Reporter',
            Value: Reporter.Name
        },
        {
            $Type: 'UI.DataField',
            Label: 'Reporter Email',
            Value: Reporter.Email
        },
        {
            $Type: 'UI.DataField',
            Label: 'Assigned To',
            Value: AssignedTo.Name
        },
        {
            $Type: 'UI.DataField',
            Label: 'Assigned Email',
            Value: AssignedTo.Email
        },
        {
            $Type: 'UI.DataField',
            Label: 'Created At',
            Value: createdAt
        },
        {
            $Type: 'UI.DataField',
            Label: 'Modified',
            Value: modifiedAt
        }
    ]},

    UI.FieldGroup #SLAInfo                           : {Data: [
        {
            $Type: 'UI.DataField',
            Label: 'SLA Deadline',
            Value: SLADeadline
        },
        {
            $Type: 'UI.DataField',
            Label: '⏱️ SLA Countdown',
            Value: SLARemaining
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'Breached',
            Value      : SLABreached,
            Criticality: SLABreached_criticality
        },
        {
            $Type: 'UI.DataField',
            Label: 'Resolved At',
            Value: ResolvedAt
        },
        {
            $Type: 'UI.DataField',
            Label: 'Resolution Hours',
            Value: ResolutionTimeHours
        },
        {
            $Type: 'UI.DataField',
            Label: 'Resolution Note',
            Value: ResolutionNote
        }
    ]},

    // OBJECT PAGE ACTION BUTTONS (with smart visibility) 
    UI.Identification                                : [
        //  BACK BUTTON (Custom Navigation) 
        {
            $Type         : 'UI.DataFieldForIntentBasedNavigation',
            Label         : '← Back to List',
            SemanticObject: 'ServiceRequests',
            Action        : 'display'
        },
        {
            $Type        : 'UI.DataFieldForAction',
            Label        : 'Assign Ticket',
            Action       : 'AssetService.assignTicket',
            ![@UI.Hidden]: {$edmJson: {$If: [
                {$Or: [
                    {$Eq: [
                        {$Path: 'Status'},
                        'Resolved'
                    ]},
                    {$Eq: [
                        {$Path: 'Status'},
                        'Closed'
                    ]}
                ]},
                true,
                false
            ]}}
        },
        {
            $Type        : 'UI.DataFieldForAction',
            Label        : 'Resolve Ticket',
            Action       : 'AssetService.resolveTicket',
            ![@UI.Hidden]: {$edmJson: {$If: [
                {$Or: [
                    {$Eq: [
                        {$Path: 'Status'},
                        'Resolved'
                    ]},
                    {$Eq: [
                        {$Path: 'Status'},
                        'Closed'
                    ]},
                    {$Eq: [
                        {$Path: 'Status'},
                        'New'
                    ]}
                ]},
                true,
                false
            ]}}
        },
        {
            $Type        : 'UI.DataFieldForAction',
            Label        : 'Escalate Ticket',
            Action       : 'AssetService.escalateTicket',
            ![@UI.Hidden]: {$edmJson: {$If: [
                {$Or: [
                    {$Eq: [
                        {$Path: 'Status'},
                        'Resolved'
                    ]},
                    {$Eq: [
                        {$Path: 'Status'},
                        'Closed'
                    ]},
                    {$Eq: [
                        {$Path: 'Status'},
                        'Escalated'
                    ]}
                ]},
                true,
                false
            ]}}
        }
    ]
);

annotate service.ServiceRequests with {
    Status       @(
        Common.Label                   : 'Status',
        Common.ValueList               : {
            CollectionPath: 'TicketStatusVH',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: Status,
                ValueListProperty: 'code'
            }]
        },
        Common.ValueListWithFixedValues: true
    );
    Priority     @(
        Common.Label                   : 'Priority',
        Common.ValueList               : {
            CollectionPath: 'TicketPriorityVH',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: Priority,
                ValueListProperty: 'code'
            }]
        },
        Common.ValueListWithFixedValues: true
    );
    Title        @(Common.Label: 'Title');
    Description  @(Common.Label: 'Description');
    SLADeadline  @(Common.Label: 'SLA Deadline');
    SLABreached  @(Common.Label: 'SLA Breached');
    SLARemaining @(Common.Label: 'SLA Countdown');
    ResolvedAt   @(Common.Label: 'Resolved At');
};

// VALUE HELP ON TICKET ACTION PARAMETERS

annotate AssetService.ServiceRequests with actions {
    assignTicket(agentID     @(
        Common.Label    : 'Select Agent',
        Common.ValueList: {
            CollectionPath: 'Employees',
            Parameters    : [
                {
                    $Type            : 'Common.ValueListParameterInOut',
                    LocalDataProperty: agentID,
                    ValueListProperty: 'ID'
                },
                {
                    $Type            : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'Name'
                },
                {
                    $Type            : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'Email'
                },
                {
                    $Type            : 'Common.ValueListParameterDisplayOnly',
                    ValueListProperty: 'Department'
                }
            ]
        }
    ) );

    resolveTicket(resolution @(Common.Label: 'Resolution Note') );

    escalateTicket(reason    @(Common.Label: 'Escalation Reason') );
};

// TICKET ANALYTICS - SLA KPI DASHBOARD

annotate service.TicketAnalytics with @(

    UI.HeaderInfo            : {
        TypeName      : 'SLA Metrics',
        TypeNamePlural: 'SLA Dashboard',
        Title         : {Value: TicketDate},
        Description   : {Value: TotalTickets}
    },

    UI.HeaderFacets          : [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'TotalFacet',
            Target: '@UI.DataPoint#TotalKPI'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'OpenFacet',
            Target: '@UI.DataPoint#OpenKPI'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'BreachedFacet',
            Target: '@UI.DataPoint#BreachedKPI'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'ResolvedFacet',
            Target: '@UI.DataPoint#ResolvedKPI'
        }
    ],

    UI.DataPoint #TotalKPI   : {
        $Type      : 'UI.DataPointType',
        Value      : TotalTickets,
        Title      : 'Total Tickets',
        Criticality: #Positive
    },
    UI.DataPoint #OpenKPI    : {
        $Type      : 'UI.DataPointType',
        Value      : OpenTickets,
        Title      : 'Open Tickets',
        Criticality: #Critical
    },
    UI.DataPoint #ResolvedKPI: {
        $Type      : 'UI.DataPointType',
        Value      : ResolvedTickets,
        Title      : 'Resolved Tickets',
        Criticality: #Positive
    },
    UI.DataPoint #BreachedKPI: {
        $Type      : 'UI.DataPointType',
        Value      : BreachedTickets,
        Title      : '🚨 Breached SLAs',
        TargetValue: 0,
        Criticality: #Negative
    },

    UI.LineItem              : [
        {
            $Type: 'UI.DataField',
            Label: 'Date',
            Value: TicketDate
        },
        {
            $Type: 'UI.DataField',
            Label: 'Total',
            Value: TotalTickets
        },
        {
            $Type: 'UI.DataField',
            Label: 'Open',
            Value: OpenTickets
        },
        {
            $Type: 'UI.DataField',
            Label: 'Resolved',
            Value: ResolvedTickets
        },
        {
            $Type: 'UI.DataField',
            Label: 'Breached',
            Value: BreachedTickets
        }
    ],

    UI.Facets                : []
);

annotate service.TicketAnalytics with {
    TicketDate      @(Common.Label: 'Date');
    TotalTickets    @(Common.Label: 'Total Tickets');
    OpenTickets     @(Common.Label: 'Open Tickets');
    ResolvedTickets @(Common.Label: 'Resolved Tickets');
    BreachedTickets @(Common.Label: '🚨 Breached');
};
