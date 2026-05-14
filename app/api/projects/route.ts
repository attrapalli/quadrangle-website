import { NextResponse } from "next/server";
import fs from "fs";
import path from "path";

export const dynamic = "force-dynamic";

const imageExtensions = new Set([
  ".jpg",
  ".jpeg",
  ".png",
  ".webp",
  ".gif",
  ".avif",
]);

const projectInfo: Record<string, { name: string; category: string; description: string }> = {
  GRAB: {
    name: "GRAB Corporate Office",
    category: "Corporate Interior",
    description: "Premium corporate office fit-out and workspace execution for GRAB.",
  },
  APOLLO: {
    name: "Apollo Hospitals",
    category: "Healthcare Interior",
    description: "Healthcare interior and renovation works with premium finishing standards.",
  },
  GXS: {
    name: "GXS Office Interior",
    category: "IT & Corporate",
    description: "Modern office interior execution with turnkey fit-out solutions for GXS.",
  },
  HP: {
    name: "HP Corporate Workspace",
    category: "Corporate Office",
    description: "Corporate workspace planning, execution and interior finishing for HP.",
  },
  HAL: {
    name: "HAL Infrastructure Project",
    category: "Government & Industrial",
    description: "Infrastructure and interior execution works for HAL facilities.",
  },
};

function toTitleCase(value: string) {
  return value
    .replace(/[-_]/g, " ")
    .replace(/\s+/g, " ")
    .trim()
    .replace(/\w\S*/g, (word) => word.charAt(0).toUpperCase() + word.slice(1).toLowerCase());
}

export async function GET() {
  const projectsDirectory = path.join(process.cwd(), "public", "projects");

  if (!fs.existsSync(projectsDirectory)) {
    return NextResponse.json({ projects: [] });
  }

  const folders = fs
    .readdirSync(projectsDirectory, { withFileTypes: true })
    .filter((entry) => entry.isDirectory())
    .map((entry) => entry.name)
    .sort((a, b) => a.localeCompare(b));

  const projects = folders
    .map((folderName) => {
      const folderPath = path.join(projectsDirectory, folderName);

      const images = fs
        .readdirSync(folderPath, { withFileTypes: true })
        .filter((entry) => entry.isFile())
        .map((entry) => entry.name)
        .filter((fileName) => imageExtensions.has(path.extname(fileName).toLowerCase()))
        .sort((a, b) => a.localeCompare(b))
        .map((fileName) => `/projects/${encodeURIComponent(folderName)}/${encodeURIComponent(fileName)}`);

      if (images.length === 0) {
        return null;
      }

      const key = folderName.toUpperCase();
      const info = projectInfo[key] || {
        name: `${toTitleCase(folderName)} Project`,
        category: "Recent Project",
        description: `Project gallery for ${toTitleCase(folderName)}.`,
      };

      return {
        slug: folderName,
        name: info.name,
        category: info.category,
        description: info.description,
        cover: images[0],
        images,
      };
    })
    .filter(Boolean);

  return NextResponse.json({ projects });
}
