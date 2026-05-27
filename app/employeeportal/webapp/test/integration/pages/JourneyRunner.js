sap.ui.define([
    "sap/fe/test/JourneyRunner",
	"employeeportal/test/integration/pages/ServiceRequestsList",
	"employeeportal/test/integration/pages/ServiceRequestsObjectPage",
	"employeeportal/test/integration/pages/CommentsObjectPage"
], function (JourneyRunner, ServiceRequestsList, ServiceRequestsObjectPage, CommentsObjectPage) {
    'use strict';

    var runner = new JourneyRunner({
        launchUrl: sap.ui.require.toUrl('employeeportal') + '/test/flp.html#app-preview',
        pages: {
			onTheServiceRequestsList: ServiceRequestsList,
			onTheServiceRequestsObjectPage: ServiceRequestsObjectPage,
			onTheCommentsObjectPage: CommentsObjectPage
        },
        async: true
    });

    return runner;
});

