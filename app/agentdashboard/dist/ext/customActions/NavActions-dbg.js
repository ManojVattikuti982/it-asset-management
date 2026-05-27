sap.ui.define([
    "sap/m/MessageToast"
], function (MessageToast) {
    'use strict';

    return {

        goToServiceRequests: function (oEvent) {
            window.location.hash = "#/ServiceRequests";
        },

        goToAssets: function (oEvent) {
            window.location.hash = "#/";
        },

        goToKPIDashboard: function (oEvent) {
            window.location.hash = "#/TicketAnalytics";
        }
    };
});