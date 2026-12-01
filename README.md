<div align="center">

<img src="assets/logo.png" width="90" alt="RetailHub logo">

# RetailHub — SQL Server + Power BI Analytics
# تحليلات RetailHub — SQL Server + Power BI

**[English](#english) · [العربية](#arabic)**

🔗 **Live interactive dashboard (EN/AR, light/dark):** `docs/index.html` — enable GitHub Pages → *Settings → Pages → Branch `main` / folder `/docs`*
🔗 **لوحة تفاعلية (عربي/إنجليزي، فاتح/داكن):** `docs/index.html` — فعّل GitHub Pages من *Settings → Pages → الفرع `main` / المجلد `/docs`*

</div>

---

<a id="english"></a>
## 🇬🇧 English

### 1. Business problem
A retailer in Saudi Arabia (Riyadh, Jeddah, Dammam, Khobar, Madinah) needs one trustworthy view of sales, profit, products and customers. The raw CSV exports contain errors that distort the numbers: a single 999-unit quantity inflated revenue from **$19.12M to $22.99M**, created a fake June spike, and changed the top product, city and segment.

### 2. Architecture
```
CSV (data/) → SQL Server (raw tables) → quality checks → cleaning + star schema → Power BI (PBIP) → HTML dashboard
```

### 3. Data-quality rules (scripts 02–03)
| Issue | Treatment |
|---|---|
| Quantity > 100 (999) | Replaced by median quantity (4) |
| Unit price ≤ 0 (−3,500) | Absolute value |
| Missing order date | Set to 2025-01-01 (documented, weak assumption) |
| Orphan CustomerID (C9999) | Mapped to `UNKNOWN` customer |
| Duplicate customers | De-duplicated (ROW_NUMBER) |
| Missing names / category | `Unknown Customer` / `Unknown` |
| City typo `Ryadh` | Standardised to `Riyadh` |

Every changed row is stored in `FactSales_Corrections` (audit trail).

### 4. Data model
Star schema: `DimCustomer`, `DimProduct`, `FactSales` (+ `DimDate` in DAX). 16+ measures including Total Revenue/Profit/Cost, Orders, AOV, Margin %, Revenue YTD, Growth %, Product Rank, Revenue per Customer, Cumulative Revenue % (Pareto).

### 5. Dashboard pages (Power BI)
1. Executive Sales Dashboard
2. Product Insights
3. Customer & Geography Analysis
4. Insights & Recommendations

| | |
|---|---|
| ![Executive](docs/screenshots/01_executive_dashboard.png) | ![Products](docs/screenshots/02_product_insights.png) |
| ![Geography](docs/screenshots/03_customer_geography.png) | ![Insights](docs/screenshots/04_insights_recommendations.png) |

### 6. Key results (cleaned data)
| KPI | Value |
|---|---|
| Revenue | $19.12M |
| Profit | $5.78M |
| Margin | 30.2% |
| Orders | 1,000 |
| Customers | 200 (+ UNKNOWN) |

### 7. How to run
1. Run `sql/01` → `02` → `03` → `04` in SQL Server (edit the CSV path in `01`). `04_validation.sql` must show PASS.
2. Open `powerbi/RetailHub.pbip` in Power BI Desktop (enable *PBIR* and *TMDL* preview features).
3. Open `docs/index.html` in any browser (no server needed).

### 8. Repository structure
```
RetailHub/
├─ data/        raw CSV files
├─ sql/         01_create_and_load_raw … 05_compare_corrections, archive/
├─ powerbi/     RetailHub.pbip + Report + SemanticModel
├─ docs/        index.html, data.js, screenshots/
├─ assets/      logo.png
└─ README.md
```

### 9. Assumptions & limits
Data is synthetic. Missing dates were set to 2025-01-01 (affects one order). Median replacement for the quantity outlier is a business assumption that should be confirmed with the data owner.

---

<a id="arabic"></a>
<div dir="rtl" align="right">

## 🇸🇦 العربية

### ١. المشكلة
تحتاج شركة تجزئة في السعودية (الرياض، جدة، الدمام، الخبر، المدينة) إلى رؤية موثوقة للمبيعات والأرباح والمنتجات والعملاء. ملفات CSV الخام فيها أخطاء تشوّه الأرقام: كمية واحدة (999 وحدة) رفعت الإيراد من **19.12 مليون إلى 22.99 مليون دولار**، وصنعت قفزة وهمية في يونيو، وغيّرت ترتيب أفضل منتج ومدينة وشريحة.

### ٢. البنية
```
CSV (data/) → SQL Server (جداول خام) → فحص الجودة → تنظيف + نموذج نجمي → Power BI (PBIP) → لوحة HTML
```

### ٣. قواعد جودة البيانات (السكربتان 02 و03)
| العيب | المعالجة |
|---|---|
| كمية أكبر من 100 (999) | استبدلت بوسيط الكمية (4) |
| سعر وحدة سالب أو صفر (−3,500) | القيمة المطلقة |
| تاريخ طلب مفقود | 2025-01-01 (افتراض موثق وضعيف) |
| عميل غير موجود (C9999) | ربط بعميل `UNKNOWN` |
| عملاء مكررون | حذف التكرار |
| اسم أو فئة مفقودة | `Unknown Customer` / `Unknown` |
| خطأ إملائي `Ryadh` | توحيد إلى `Riyadh` |

كل صف تغيّر محفوظ في جدول `FactSales_Corrections` (سجل تدقيق).

### ٤. نموذج البيانات
نموذج نجمي: `DimCustomer` و`DimProduct` و`FactSales` (+ `DimDate` في DAX). أكثر من 16 مقياساً: الإيراد والربح والتكلفة والطلبات ومتوسط الطلب والهامش والإيراد التراكمي السنوي والنمو وترتيب المنتج والإيراد لكل عميل ونسبة الإيراد التراكمي (باريتو).

### ٥. صفحات اللوحة (Power BI)
١. لوحة المبيعات التنفيذية ٢. تحليل المنتجات ٣. العملاء والجغرافيا ٤. الاستنتاجات والتوصيات (الصور أعلاه في القسم الإنجليزي).

### ٦. أهم النتائج (بعد التنظيف)
| المؤشر | القيمة |
|---|---|
| الإيراد | 19.12 مليون $ |
| الربح | 5.78 مليون $ |
| الهامش | 30.2% |
| الطلبات | 1,000 |
| العملاء | 200 (+ UNKNOWN) |

### ٧. طريقة التشغيل
١. شغّل `sql/01` ثم `02` ثم `03` ثم `04` في SQL Server (عدّل مسار CSV في `01`). يجب أن يُظهر `04_validation.sql` نتيجة PASS.
٢. افتح `powerbi/RetailHub.pbip` في Power BI Desktop (فعّل ميزتي PBIR وTMDL التجريبيتين).
٣. افتح `docs/index.html` في أي متصفح (لا يحتاج خادماً).

### ٨. الافتراضات والحدود
البيانات تجريبية. التواريخ المفقودة ضُبطت على 2025-01-01 (تؤثر على طلب واحد). استبدال الكمية الشاذة بالوسيط افتراض عملي يجب تأكيده مع مالك البيانات.

</div>

---

**Author / المؤلف:** Saleh Mahbub · [GitHub: Salehmsa](https://github.com/Salehmsa)
