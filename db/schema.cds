namespace itam;

using {
     cuid,
     managed
} from '@sap/cds/common';

type AssetType    : String enum {
     Hardware;
     Software;
     Peripheral;
     Network;
}

type AssetStatus  : String enum {
     Available;
     Assigned;
     UnderMaintenance;
     Retired;
}

type RequestType  : String enum {
     Incident;
     Problem;
     ChangeRequest;
     ServiceRequest;
}

type Priority     : String enum {
     Critical;
     High;
     Medium;
     Low;
}

type TicketStatus : String enum {
     New;
     InProgress;
     OnHold;
     Escalated;
     Resolved;
     Closed;
}

entity Employees : cuid {

     Name           : String(100);
     Email          : String(100);
     Department     : String(100);
     Location       : String(100);

     IsAgent        : Boolean default false;
     IsSenior       : Boolean default false;

     LastAssignedAt : DateTime;

     Assets         : Association to many Assets
                           on Assets.AssignedTo = $self;
}

entity Assets : cuid {

     AssetTag           : String(50);
     AssetType          : AssetType;
     Name               : String(100);
     Brand              : String(50);
     Model              : String(50);

     PurchaseDate       : Date;
     WarrantyExpiry     : Date;

     Status             : AssetStatus default 'Available';

     AssignedTo         : Association to Employees;

     Status_criticality : Integer = case
                                         Status
                                         when 'Available'
                                              then 3 // Green
                                         when 'Assigned'
                                              then 5 // Blue
                                         when 'UnderMaintenance'
                                              then 2 // Orange
                                         when 'Retired'
                                              then 0 // Grey
                                         else 0
                                    end;
}

entity SLAConfig : cuid {

     Priority        : Priority;
     ResponseHours   : Integer;
     ResolutionHours : Integer;
}

entity ServiceRequests : cuid, managed {

     RequestType                   : RequestType;
     Title                         : String(200);
     Description                   : String(2000);

     Priority                      : Priority default 'Medium';
     Status                        : TicketStatus default 'New';

     Reporter                      : Association to Employees;
     AssignedTo                    : Association to Employees;

     SLADeadline                   : DateTime;
     ResolvedAt                    : DateTime;

     SLABreached                   : Boolean default false;

     ResolutionTimeHours           : Integer;

     ResolutionNote                : String(2000);

     comments                      : Composition of many Comments
                                          on comments.ServiceRequest = $self;

     // Criticality values:
     //   0 = Neutral (grey)
     //   1 = Negative (red)
     //   2 = Critical (orange)
     //   3 = Positive (green)
     //   5 = Information (blue)

     Priority_criticality          : Integer = case
                                                    Priority
                                                    when 'Critical'
                                                         then 1
                                                    when 'High'
                                                         then 2
                                                    when 'Medium'
                                                         then 5
                                                    when 'Low'
                                                         then 3
                                                    else 0
                                               end;

     Status_criticality            : Integer = case
                                                    Status
                                                    when 'New'
                                                         then 5
                                                    when 'InProgress'
                                                         then 2
                                                    when 'OnHold'
                                                         then 0
                                                    when 'Escalated'
                                                         then 1
                                                    when 'Resolved'
                                                         then 3
                                                    when 'Closed'
                                                         then 0
                                                    else 0
                                               end;

     SLABreached_criticality       : Integer = case
                                                    SLABreached
                                                    when true
                                                         then 1
                                                    when false
                                                         then 3
                                                    else 0
                                               end;
     virtual SLAStatus_criticality : Integer;

     virtual SLARemaining : String(100);
}

entity Comments : cuid {

     ServiceRequest : Association to ServiceRequests;
     Author         : Association to Employees;

     CommentText    : String(2000);

     CreatedAt      : DateTime;
}


entity TicketAnalytics {

     key ID              : UUID;

         TicketDate      : Date;

         TotalTickets    : Integer;
         OpenTickets     : Integer;
         ResolvedTickets : Integer;
         BreachedTickets : Integer;
}
