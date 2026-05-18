const { genkit, z } = require("genkit");
const { googleAI } = require("@genkit-ai/googleai");

const ai = genkit({
    plugins: [
        googleAI({
            apiKey: process.env.GOOGLE_API_KEY,
        }),
    ],
});

const chatFlow = ai.defineFlow(
    {
        name: "chatFlow",
        inputSchema: z.object({
            messages: z.array(
                z.object({
                    role: z.string(),
                    content: z.string(),
                })
            ),
        }),
    },
    async (input) => {

        const history = input.messages
            .map((m) => `${m.role}: ${m.content}`)
            .join("\n");

        const response = await ai.generate({
            model: googleAI.model("gemini-2.5-flash"),
            prompt: history,
        });

        return response.text;
    }
);

module.exports = { chatFlow };
