import type {NextConfig} from "next";

// Hosts from SERVER_NAME (comma separated URLs) may reach the dev server through nginx
const devOrigins = (process.env.SERVER_NAME ?? "")
    .split(",")
    .map((url) => url.trim().replace(/^\w+:\/\//, "").replace(/[:/].*$/, ""))
    .filter(Boolean);

const nextConfig: NextConfig = {
    allowedDevOrigins: devOrigins,
    // Tailwind CSS v4 is compiled by its Turbopack loader (set up by create-next-app)
    turbopack: {
        rules: {
            "*.css": {
                loaders: ["@tailwindcss/turbopack"],
                as: "*.css",
            },
        },
    },
};

export default nextConfig;
