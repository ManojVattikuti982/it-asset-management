sap.ui.define([
    "sap/m/MessageBox",
    "sap/m/MessageToast"
], function (MessageBox, MessageToast) {
    "use strict";

    return {

        onGetBreachedSLAs: function () {

            const oExtensionAPI = this;
            const oModel = oExtensionAPI.getModel();

            MessageToast.show("Fetching breached SLAs...");

            const oActionBinding =
                oModel.bindContext("/getBreachedSLAs(...)");

            oActionBinding.execute()
                .then(function () {

                    const oContext =
                        oActionBinding.getBoundContext();

                    const oData =
                        oContext.getObject();

                    console.log("Result:", oData);

                    let sResult = "";

                    if (oData && oData.value) {

                        if (Array.isArray(oData.value)) {

                            sResult =
                                oData.value[0] || "";

                        } else {

                            sResult = oData.value;
                        }
                    }

                    if (!sResult) {

                        sResult =
                            "🎉 No breached SLAs found!";
                    }

                    MessageBox.warning(sResult, {
                        title: "🚨 Breached SLAs Report",
                        contentWidth: "35em"
                    });

                    oExtensionAPI.refresh();

                })
                .catch(function (oError) {

                    console.error("Error:", oError);

                    MessageBox.error(
                        "Failed: " +
                        (oError.message || "Unknown error")
                    );
                });
        }
    };
});