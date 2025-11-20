
import { Category } from '#db/mongodb/models/itemSchemas/index.js';

export async function getCategories(request, response) {
    try {
        const id = request?.body?.id;

        let category, rawResponse = { status: 404, response: []};

        if (id == null) {
            category = await Category.find();
        } else {
            category = await Category.findById(id);
        }

        if (category != null) {
            rawResponse.status = 200;
            rawResponse.response = Array.isArray(category) ? category : [category];
        }

        return response.status(rawResponse.status).json(rawResponse.response);
    } catch (err) {
        process.log.write(err.message);
        return response.status(500).json({ error: 'Server error' });
    }
}