
require("dotenv").config();

const prisma = require("../src/config/prisma");

// ==========================================
// PLAYNEX GAME CATALOGUE
// ==========================================

const games = [
  // ========================
  // PC GAMES
  // ========================
  {
    title: "Counter-Strike 2",
    platform: "PC",
    genre: "FPS",
    description:
      "Competitive 5v5 tactical shooting game.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "Dota 2",
    platform: "PC",
    genre: "MOBA",
    description:
      "Multiplayer strategy game featuring team battles.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "PUBG: Battlegrounds",
    platform: "PC",
    genre: "Battle Royale",
    description:
      "Multiplayer survival battle royale game.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "Fortnite",
    platform: "PC",
    genre: "Battle Royale",
    description:
      "Online multiplayer battle royale game.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "Apex Legends",
    platform: "PC",
    genre: "Battle Royale",
    description:
      "Hero-based multiplayer battle royale shooter.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "Minecraft",
    platform: "PC",
    genre: "Sandbox",
    description:
      "Creative building and survival adventure game.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "Rocket League",
    platform: "PC",
    genre: "Sports",
    description:
      "Competitive football game played with cars.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "League of Legends",
    platform: "PC",
    genre: "MOBA",
    description:
      "Team-based multiplayer strategy game.",
    coverUrl: null,
    isActive: true
  },

  // ========================
  // PS5 GAMES
  // ========================
  {
    title: "EA SPORTS FC 26",
    platform: "PS5",
    genre: "Sports",
    description:
      "Football simulation game for PlayStation 5.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "Marvel's Spider-Man 2",
    platform: "PS5",
    genre: "Action Adventure",
    description:
      "Superhero action-adventure game.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "God of War Ragnarök",
    platform: "PS5",
    genre: "Action Adventure",
    description:
      "Mythology-inspired action-adventure game.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "Tekken 8",
    platform: "PS5",
    genre: "Fighting",
    description:
      "Competitive 3D fighting game.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "Gran Turismo 7",
    platform: "PS5",
    genre: "Racing",
    description:
      "Realistic car racing simulation.",
    coverUrl: null,
    isActive: true
  },
  {
    title: "Mortal Kombat 1",
    platform: "PS5",
    genre: "Fighting",
    description:
      "Competitive one-on-one fighting game.",
    coverUrl: null,
    isActive: true
  }
];

// ==========================================
// SEED GAMES
// ==========================================

async function main() {
  console.log("Seeding Playnex games...");

  let count = 0;

  for (const game of games) {
    await prisma.game.upsert({
      where: {
        title_platform: {
          title: game.title,
          platform: game.platform
        }
      },
      update: {},
      create: game
    });

    count++;

    console.log(
      `Added or already exists: ${game.title} (${game.platform})`
    );
  }

  const total = await prisma.game.count();

  console.log("===========================");
  console.log(`Processed: ${count} games`);
  console.log(`Total games in database: ${total}`);
  console.log("Playnex game catalogue seeded!");
}

main()
  .catch((error) => {
    console.error("Game seed failed:", error);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
