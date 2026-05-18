const { onRequest } = require("firebase-functions/https");
const logger = require("firebase-functions/logger");

const { chatFlow } = require("./flow");

exports.chat = onRequest(
    {
        secrets: ["GOOGLE_API_KEY"],
    },
    async (req, res) => {

        try {

            const messages = req.body.messages;

            const result = await chatFlow({
                messages,
            });

            res.json({
                success: true,
                data: result,
            });

        } catch (error) {

            logger.error(error);

            res.status(500).json({
                success: false,
                error: error.toString(),
            });
        }
    }
);