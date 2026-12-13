# मुंगेली धान उपार्जन मास्टर रिपोर्ट (PWA)

## GitHub Pages पर अपलोड व मोबाइल में इंस्टॉल कैसे करें
1. GitHub पर एक नया **Public Repository** बनाएँ (जैसे `mungeli-report-pwa`)।
2. इस ZIP को एक्सट्रैक्ट करके सभी 5 फ़ाइलें (`index.html`, `manifest.json`, `sw.js`, `icon-192.png`, `icon-512.png`) रिपॉजिटरी के रूट फ़ोल्डर में अपलोड करें।
3. **Settings → Pages → Branch: `main` (root) → Save** करें।
4. 1 मिनट में आपका लाइव HTTPS लिंक तैयार हो जाएगा (`https://<username>.github.io/mungeli-report-pwa/`)।
5. मोबाइल Chrome में उस लिंक को खोलें → ऊपर **⋮ → Add to Home screen / ऐप इंस्टॉल करें** दबाएँ।

## रियल-टाइम अपडेट
इसमें **Network-First Service Worker (`sw.js`)** लगा है—जब भी आप GitHub पर `index.html` में कोई भी बदलाव करेंगे, मोबाइल ऐप खोलते ही नया अपडेट अपने-आप लाइव लोड हो जाएगा।
