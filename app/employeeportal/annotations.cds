using TicketService as service from '../../srv/ticket-service';

// SERVICE REQUESTS - MAIN ANNOTATIONS

annotate service.ServiceRequests with @(

    //  HEADER OF OBJECT PAGE 
    UI.HeaderInfo                : {
        TypeName      : 'Service Request',
        TypeNamePlural: 'Service Requests',
        Title         : {Value: Title},
        Description   : {Value: RequestType},
        ImageUrl      : 'sap-icon://sys-help'
    },

    //  HEADER FACETS - Quick info at top of object page 
    UI.HeaderFacets              : [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'PriorityHeaderFacet',
            Target: '@UI.FieldGroup#PriorityHeader'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'StatusHeaderFacet',
            Target: '@UI.FieldGroup#StatusHeader'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'SLAHeaderFacet',
            Target: '@UI.FieldGroup#SLAHeader'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'AssignedHeaderFacet',
            Target: '@UI.FieldGroup#AssignedHeader'
        }
    ],

    UI.FieldGroup #PriorityHeader: {
        $Type: 'UI.FieldGroupType',
        Data : [{
            $Type      : 'UI.DataField',
            Label      : 'Priority',
            Value      : Priority,
            Criticality: Priority_criticality
        }]
    },

    UI.FieldGroup #StatusHeader  : {
        $Type: 'UI.FieldGroupType',
        Data : [{
            $Type      : 'UI.DataField',
            Label      : 'Status',
            Value      : Status,
            Criticality: Status_criticality
        }]
    },

    UI.FieldGroup #SLAHeader     : {
        $Type: 'UI.FieldGroupType',
        Data : [
            {
                $Type: 'UI.DataField',
                Label: 'SLA Deadline',
                Value: SLADeadline
            },
            {
                $Type      : 'UI.DataField',
                Label      : 'SLA Breached',
                Value      : SLABreached,
                Criticality: SLABreached_criticality
            }
        ]
    },

    UI.FieldGroup #AssignedHeader: {
        $Type: 'UI.FieldGroupType',
        Data : [{
            $Type: 'UI.DataField',
            Label: 'Assigned To',
            Value: AssignedTo.Name
        }]
    },

    //  LIST REPORT COLUMNS (NO AGENT BUTTONS!) 
    UI.LineItem                  : [
        {
            $Type: 'UI.DataField',
            Label: 'Type',
            Value: RequestType
        },
        {
            $Type: 'UI.DataField',
            Label: 'Title',
            Value: Title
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
        },
        {
            $Type: 'UI.DataField',
            Label: 'SLA Deadline',
            Value: SLADeadline
        },
        {
            $Type: 'UI.DataField',
            Label: 'Assigned To',
            Value: AssignedTo.Name
        },
        {
            $Type      : 'UI.DataField',
            Label      : 'SLA Breached',
            Value      : SLABreached,
            Criticality: SLABreached_criticality
        }
    ],

    //  FILTER BAR FIELDS 
    UI.SelectionFields           : [
        RequestType,
        Status,
        Priority,
        SLABreached
    ],

    //  OBJECT PAGE TABS (FACETS) 
    UI.Facets                    : [
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'GeneralInfoFacet',
            Label : 'General Information',
            Target: '@UI.FieldGroup#GeneralInfo'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'AssignmentFacet',
            Label : 'Assignment Details',
            Target: '@UI.FieldGroup#AssignmentInfo'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'SLAFacet',
            Label : 'SLA & Resolution',
            Target: '@UI.FieldGroup#SLAInfo'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'CommentsFacet',
            Label : 'Comments',
            Target: 'comments/@UI.LineItem'
        },
        {
            $Type : 'UI.ReferenceFacet',
            ID    : 'ReporterAssetsFacet',
            Label : '📦 My Assets',
            Target: 'Reporter/Assets/@UI.LineItem'
        }
    ],

    //  FIELD GROUP: GENERAL INFORMATION 
    UI.FieldGroup #GeneralInfo   : {
        $Type: 'UI.FieldGroupType',
        Data : [
            {
                $Type: 'UI.DataField',
                Label: 'Request Type',
                Value: RequestType
            },
            {
                $Type: 'UI.DataField',
                Label: 'Title',
                Value: Title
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
        ]
    },

    //  FIELD GROUP: ASSIGNMENT INFORMATION 
    UI.FieldGroup #AssignmentInfo: {
        $Type: 'UI.FieldGroupType',
        Data : [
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
                Label: 'Assigned To Email',
                Value: AssignedTo.Email
            },
            {
                $Type: 'UI.DataField',
                Label: 'Created On',
                Value: createdAt
            },
            {
                $Type: 'UI.DataField',
                Label: 'Last Modified',
                Value: modifiedAt
            }
        ]
    },

    // ─── FIELD GROUP: SLA & RESOLUTION ───────────────────────────────────────
    UI.FieldGroup #SLAInfo       : {
        $Type: 'UI.FieldGroupType',
        Data : [
            {
                $Type: 'UI.DataField',
                Label: 'SLA Deadline',
                Value: SLADeadline
            },
            {
                $Type      : 'UI.DataField',
                Label      : 'SLA Breached',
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
                Label: 'Resolution Time (Hours)',
                Value: ResolutionTimeHours
            },
            {
                $Type: 'UI.DataField',
                Label: 'Resolution Note',
                Value: ResolutionNote
            }
        ]
    }

// ❌ NO UI.Identification block - Employees can't perform agent actions!
);

// VALUE LIST - REPORTER

annotate service.ServiceRequests with {
    Reporter @Common.ValueList: {
        $Type         : 'Common.ValueListType',
        CollectionPath: 'Employees',
        Parameters    : [
            {
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: Reporter_ID,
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

// VALUE LIST - ASSIGNED TO

annotate service.ServiceRequests with {
    AssignedTo @Common.ValueList: {
        $Type         : 'Common.ValueListType',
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

// VALUE HELP FOR ENUM FIELDS (Dropdowns in Filters & Forms)

annotate service.ServiceRequests with {

    RequestType         @(
        Common.Label                   : 'Request Type',
        Common.ValueList               : {
            CollectionPath: 'RequestTypeVH',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: RequestType,
                ValueListProperty: 'code'
            }]
        },
        Common.ValueListWithFixedValues: true
    );

    Status              @(
        Common.Label                   : 'Status',
        Common.ValueList               : {
            CollectionPath: 'StatusVH',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: Status,
                ValueListProperty: 'code'
            }]
        },
        Common.ValueListWithFixedValues: true
    );

    Priority            @(
        Common.Label                   : 'Priority',
        Common.ValueList               : {
            CollectionPath: 'PriorityVH',
            Parameters    : [{
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: Priority,
                ValueListProperty: 'code'
            }]
        },
        Common.ValueListWithFixedValues: true
    );

    SLABreached         @(Common.Label: 'SLA Breached');
    Title               @(Common.Label: 'Title');
    Description         @(Common.Label: 'Description');
    SLADeadline         @(Common.Label: 'SLA Deadline');
    ResolvedAt          @(Common.Label: 'Resolved At');
    ResolutionTimeHours @(Common.Label: 'Resolution Hours');
    ResolutionNote      @(Common.Label: 'Resolution Note');
};

// COMMENTS - LINE ITEM FOR OBJECT PAGE TABLE

annotate service.Comments with @(UI.LineItem: [
    {
        $Type: 'UI.DataField',
        Label: 'Author',
        Value: Author.Name
    },
    {
        $Type: 'UI.DataField',
        Label: 'Comment',
        Value: CommentText
    },
    {
        $Type: 'UI.DataField',
        Label: 'Created At',
        Value: CreatedAt
    }
]);

annotate service.Comments with {
    Author @Common.ValueList: {
        $Type         : 'Common.ValueListType',
        CollectionPath: 'Employees',
        Parameters    : [
            {
                $Type            : 'Common.ValueListParameterInOut',
                LocalDataProperty: Author_ID,
                ValueListProperty: 'ID'
            },
            {
                $Type            : 'Common.ValueListParameterDisplayOnly',
                ValueListProperty: 'Name'
            }
        ]
    }
};

// ASSETS - "MY ASSETS" TAB (Inside Ticket Object Page)

annotate service.Assets with @(UI.LineItem: [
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
        $Type: 'UI.DataField',
        Label: 'Status',
        Value: Status
    },
    {
        $Type: 'UI.DataField',
        Label: 'Warranty Expiry',
        Value: WarrantyExpiry
    }
]);

annotate service.Assets with {
    AssetTag       @(Common.Label: 'Asset Tag');
    Name           @(Common.Label: 'Asset Name');
    AssetType      @(Common.Label: 'Asset Type');
    Brand          @(Common.Label: 'Brand');
    Model          @(Common.Label: 'Model');
    Status         @(Common.Label: 'Status');
    PurchaseDate   @(Common.Label: 'Purchase Date');
    WarrantyExpiry @(Common.Label: 'Warranty Expiry');
};
