/**
 * Seeds the `products` collection for the fashion store app.
 *
 * Prereqs:
 * 1. Firebase Console → Project settings → Service accounts → Generate new private key
 *    Save the JSON file as: tools/serviceAccountKey.json
 *    (or set GOOGLE_APPLICATION_CREDENTIALS to that file’s path)
 *
 * 2. Install deps (required once):
 *    cd tools
 *    npm install
 *
 * 3. Run the seeder:
 *    npm run seed
 *    (or: node seed_products.mjs)
 *
 *    From repo root (after npm install in tools/):
 *    node tools/seed_products.mjs
 *
 * Admin SDK bypasses Firestore security rules. Uses the same fields as lib/models/product.dart.
 * All `price` values are in Sri Lankan Rupees (LKR).
 */

import { readFileSync, existsSync } from "fs";
import { dirname, join } from "path";
import { fileURLToPath } from "url";
import admin from "firebase-admin";

const __dirname = dirname(fileURLToPath(import.meta.url));

function initAdmin() {
  const fromEnv = process.env.GOOGLE_APPLICATION_CREDENTIALS;
  const defaultPath = join(__dirname, "serviceAccountKey.json");
  const path = fromEnv || defaultPath;

  if (!existsSync(path)) {
    console.error(
      "Missing service account JSON. Place it at tools/serviceAccountKey.json\n" +
        "or set GOOGLE_APPLICATION_CREDENTIALS to the file path.",
    );
    process.exit(1);
  }

  const cred = JSON.parse(readFileSync(path, "utf8"));
  admin.initializeApp({
    credential: admin.credential.cert(cred),
  });
}

const FieldValue = admin.firestore.FieldValue;

/**
 * Matches app filters: Men | Women | Shoes | Accessories
 * Fields: name, category, price, imageUrl, description?, detailCategory?, sizes[], isFeatured, createdAt
 */
const products = [
  {
    id: "prod_linen_blazer",
    data: {
      name: "Linen Blazer",
      category: "Men",
      price: 42990,
      imageUrl:
        "https://images.pexels.com/photos/797326/pexels-photo-7697326.jpeg?auto=compress&cs=tinysrgb&w=80",
      description:
        "Lightweight linen blend blazer with a relaxed silhouette. Easy to dress up or down.",
      detailCategory: "Men · Outerwear",
      sizes: ["S", "M", "L", "XL"],
      isFeatured: true,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_silk_midi_dress",
    data: {
      name: "Silk Midi Dress",
      category: "Women",
      price: 28990,
      imageUrl:
        "https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=800&q=80",
      description:
        "Soft silk-blend midi dress with a flattering cut for day or evening.",
      detailCategory: "Women · Dresses",
      sizes: ["XS", "S", "M", "L"],
      isFeatured: true,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_classic_loafers",
    data: {
      name: "Classic Loafers",
      category: "Shoes",
      price: 51990,
      imageUrl:
        "https://images.unsplash.com/photo-1549298916-b41d501d3772?w=800&q=80",
      description:
        "Leather loafers with cushioned insole. Polished look for work or weekends.",
      detailCategory: "Shoes · Formal (UK sizes)",
      sizes: ["6", "7", "8", "9", "10", "11"],
      isFeatured: true,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_leather_tote",
    data: {
      name: "Leather Tote",
      category: "Accessories",
      price: 31990,
      imageUrl:
        "https://images.pexels.com/photos/1152077/pexels-photo-1152077.jpeg?auto=compress&cs=tinysrgb&w=800",
      description:
        "Structured leather tote with room for laptop and daily essentials.",
      detailCategory: "Accessories · Bags",
      sizes: ["One Size"],
      isFeatured: true,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_cotton_oxford",
    data: {
      name: "Cotton Oxford Shirt",
      category: "Men",
      price: 20990,
      imageUrl:
        "https://images.unsplash.com/photo-1602810318383-e386cc2a3ccf?w=800&q=80",
      description: "Crisp cotton oxford. Breathable and easy to layer.",
      detailCategory: "Men · Shirts",
      sizes: ["S", "M", "L", "XL", "XXL"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_running_sneakers",
    data: {
      name: "Running Sneakers",
      category: "Shoes",
      price: 39990,
      imageUrl:
        "https://images.unsplash.com/photo-1606107557195-0e29a4b5b4aa?w=800&q=80",
      description:
        "Lightweight trainers with responsive cushioning for everyday miles.",
      detailCategory: "Shoes · Athletic (UK sizes)",
      sizes: ["6", "7", "8", "9", "10", "11", "12"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_wool_coat",
    data: {
      name: "Wool Blend Coat",
      category: "Women",
      price: 61990,
      imageUrl:
        "https://images.unsplash.com/photo-1539533018447-63fcce2678e3?w=800&q=80",
      description:
        "Warm wool-blend coat with clean lines and side pockets.",
      detailCategory: "Women · Outerwear",
      sizes: ["XS", "S", "M", "L"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_minimal_watch",
    data: {
      name: "Minimal Watch",
      category: "Accessories",
      price: 47990,
      imageUrl:
        "https://images.pexels.com/photos/280956/pexels-photo-280956.jpeg?auto=compress&cs=tinysrgb&w=800",
      description:
        "Slim case, leather strap, and a clean dial for everyday wear.",
      detailCategory: "Accessories · Watches",
      sizes: ["One Size"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_slim_jeans",
    data: {
      name: "Slim Fit Jeans",
      category: "Men",
      price: 25990,
      imageUrl:
        "https://images.pexels.com/photos/1598507/pexels-photo-1598507.jpeg?auto=compress&cs=tinysrgb&w=800",
      description:
        "Stretch denim with a slim leg. Classic indigo wash.",
      detailCategory: "Men · Denim",
      sizes: ["28", "30", "32", "34", "36"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_knit_sweater",
    data: {
      name: "Cable Knit Sweater",
      category: "Women",
      price: 23990,
      imageUrl:
        "https://images.unsplash.com/photo-1576566588028-4147f3842f27?w=800&q=80",
      description:
        "Soft cable knit with ribbed cuffs. Cozy for cooler days.",
      detailCategory: "Women · Knitwear",
      sizes: ["S", "M", "L", "XL"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_essential_crew_tee",
    data: {
      name: "Essential Crew Tee",
      category: "Men",
      price: 8990,
      imageUrl:
        "https://images.unsplash.com/photo-1521572163474-6864f9cf17ab?w=800&q=80",
      description:
        "Soft cotton crew neck in a relaxed fit. Everyday layering staple.",
      detailCategory: "Men · Basics",
      sizes: ["S", "M", "L", "XL", "XXL"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_crossbody_mini_bag",
    data: {
      name: "Crossbody Mini Bag",
      category: "Accessories",
      price: 18990,
      imageUrl:
        "https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=800&q=80",
      description:
        "Compact crossbody with adjustable strap. Fits phone, keys, and cards.",
      detailCategory: "Accessories · Bags",
      sizes: ["One Size"],
      isFeatured: true,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_canvas_lace_sneakers",
    data: {
      name: "Canvas Lace Sneakers",
      category: "Shoes",
      price: 22990,
      imageUrl:
        "https://images.unsplash.com/photo-1460353581641-37baddab0fa2?w=800&q=80",
      description:
        "Light canvas uppers with rubber sole. Casual everyday pair.",
      detailCategory: "Shoes · Casual (UK sizes)",
      sizes: ["6", "7", "8", "9", "10", "11"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_tailored_chinos",
    data: {
      name: "Tailored Chinos",
      category: "Men",
      price: 34990,
      imageUrl:
        "https://images.pexels.com/photos/6764009/pexels-photo-6764009.jpeg?auto=compress&cs=tinysrgb&w=800",
      description:
        "Tapered leg chinos in stretch cotton. Office-to-weekend friendly.",
      detailCategory: "Men · Trousers",
      sizes: ["30", "32", "34", "36", "38"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_floral_wrap_blouse",
    data: {
      name: "Floral Wrap Blouse",
      category: "Women",
      price: 17990,
      imageUrl:
        "https://images.unsplash.com/photo-1434389677669-e08b4cac3105?w=800&q=80",
      description:
        "Lightweight wrap blouse with a subtle floral print. Pair with jeans or skirts.",
      detailCategory: "Women · Tops",
      sizes: ["XS", "S", "M", "L"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
  {
    id: "prod_classic_leather_belt",
    data: {
      name: "Classic Leather Belt",
      category: "Accessories",
      price: 12990,
      imageUrl:
        "https://images.pexels.com/photos/234248/pexels-photo-234248.jpeg?auto=compress&cs=tinysrgb&w=800",
      description:
        "Full-grain leather belt with brushed metal buckle. Adjustable fit.",
      detailCategory: "Accessories · Belts",
      sizes: ["S", "M", "L"],
      isFeatured: false,
      createdAt: FieldValue.serverTimestamp(),
    },
  },
];

async function seed() {
  initAdmin();
  const db = admin.firestore();
  let batch = db.batch();
  let count = 0;

  for (const p of products) {
    const ref = db.collection("products").doc(p.id);
    batch.set(ref, p.data, { merge: true });
    count++;
    if (count % 400 === 0) {
      await batch.commit();
      batch = db.batch();
    }
  }

  await batch.commit();
  console.log(`Done. Wrote ${products.length} documents to products/ (merge: true).`);
  process.exit(0);
}

seed().catch((e) => {
  console.error(e);
  process.exit(1);
});
