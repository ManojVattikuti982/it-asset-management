using {itam} from '../db/schema';

service AssetService @(requires: 'authenticated-user') {

  @restrict: [
    {
      grant: 'READ',
      to   : [
        'Employee',
        'ITAgent',
        'ITManager',
        'Administrator'
      ]
    },
    {
      grant: [
        'CREATE',
        'UPDATE',
        'DELETE'
      ],
      to   : [
        'ITManager',
        'Administrator'
      ]
    }
  ]
  entity Employees       as projection on itam.Employees;

  @restrict: [
    {
      grant: 'READ',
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
        'ITManager',
        'Administrator'
      ]
    }
  ]
  entity Assets          as projection on itam.Assets
    actions {
      action assignAssetToEmployee(employeeID: UUID) returns Assets;
      action returnAssetAction()                     returns Assets;
    };

  entity ServiceRequests as
    projection on itam.ServiceRequests {
      *
    }
    actions {
      action assignTicket(agentID: UUID)       returns ServiceRequests;
      action resolveTicket(resolution: String) returns ServiceRequests;
      action escalateTicket(reason: String)    returns ServiceRequests;
    };

  action   assignAsset(assetID: UUID, employeeID: UUID) returns String;

  action   returnAsset(assetID: UUID)                   returns String;

  function getAssetsByEmployee(employeeID: UUID)        returns array of Assets;

  // Value help entities for enum dropdowns
  @readonly
  entity AssetTypeVH {
    key code : String;
        name : String;
  };

  @readonly
  entity AssetStatusVH {
    key code : String;
        name : String;
  };

  @readonly
  entity BrandVH {
    key code : String;
        name : String;
  };

  function getSLAKPIs()                                 returns {
    totalAssets      : Integer;
    assignedAssets   : Integer;
    availableAssets  : Integer;
    underMaintenance : Integer;
    totalTickets     : Integer;
    breachedTickets  : Integer;
    resolvedOnTime   : Integer;
    breachPercentage : String;
  };

  @readonly
  entity TicketStatusVH {
    key code : String;
        name : String;
  };

  @readonly
  entity TicketPriorityVH {
    key code : String;
        name : String;
  };

  @readonly
  entity TicketAnalytics as projection on itam.TicketAnalytics;

}
