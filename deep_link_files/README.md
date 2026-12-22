# ملفات فتح لينكات الإعلانات في التطبيق

الملفين دول بيخلوا لينكات زي `https://by3li.com/ad/158` تفتح في تطبيق بيعلي بدل المتصفح.

## مكان الرفع على الموقع

ارفع الملفين جوه فولدر `.well-known` في جذر الموقع، على الدومينين الاتنين:

```
https://by3li.com/.well-known/assetlinks.json
https://by3li.com/.well-known/apple-app-site-association
https://www.by3li.com/.well-known/assetlinks.json
https://www.by3li.com/.well-known/apple-app-site-association
```

لو الموقع Next.js: حطهم في `public/.well-known/`.

## شروط مهمة

- ملف `apple-app-site-association` من غير أي امتداد. ما تضيفش `.json`.
- لازم الملفين يرجعوا 200 على `by3li.com` نفسه، **من غير redirect** لـ www. أندرويد وآبل ما بيتبعوش الـ redirect.
- `Content-Type: application/json`.

## البصمات اللي في `assetlinks.json`

- أول 3 بصمات: من Play Console (App signing)، وفيهم المفتاح الحالي والمفاتيح القديمة، عشان اللينكات تشتغل عند كل اليوزرز مهما كانت نسختهم.
- آخر بصمة: مفتاح الـ debug، عشان التجربة من Android Studio.

## التأكد بعد الرفع

```bash
curl -i https://by3li.com/.well-known/assetlinks.json
curl -i https://by3li.com/.well-known/apple-app-site-association
```

المفروض الاتنين يرجعوا `HTTP/2 200` على طول.
