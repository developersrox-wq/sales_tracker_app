
import { Translation } from '#db/mongodb/models/translationsSchemas/index.js';

export default async function routeLanguages(req, res) {
    try {
        const languageType = req?.body?.locale ?? 'en';
        let language = await Translation.findById(languageType);

        if (language == null) return res.status(404).end({
            error : 'Locale Not Found' 
        });

        return res.status(200).json(language);
    } catch (err) {
        process.log.write(err.message);
        return res.status(500).json({ error: 'Server error' });
    }
}