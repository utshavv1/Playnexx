
const express = require("express");
const Joi = require("joi");

const prisma = require("../config/prisma");
const protect = require("../middlewares/auth.middleware");
const allowRoles = require("../middlewares/role.middleware");
const validate = require("../middlewares/validate.middleware");
const asyncHandler = require("../utils/asyncHandler");

const router = express.Router();

const gameSchema = Joi.object({
  title: Joi.string().trim().min(2).max(120).required(),
  platform: Joi.string()
    .valid("PC", "PS5", "VR")
    .required(),
  genre: Joi.string().trim().min(2).max(80).required(),
  description: Joi.string()
    .trim().max(1000).allow("", null),
  coverUrl: Joi.string()
    .uri({ scheme: ["http", "https"] })
    .allow("", null),
  isActive: Joi.boolean()
});

const updateSchema = gameSchema.fork(
  ["title", "platform", "genre"],
  field => field.optional()
).min(1);

// ==========================================
// GET /api/games
// Public catalogue for Flutter
// ==========================================
router.get("/", asyncHandler(async (req, res) => {
  const { error, value } = Joi.object({
    search: Joi.string().trim().max(100).allow(""),
    platform: Joi.string().valid("PC", "PS5", "VR")
  }).validate(req.query);

  if (error) {
    return res.status(400).json({
      status: "error",
      data: null,
      message: error.details[0].message
    });
  }

  const games = await prisma.game.findMany({
    where: {
      isActive: true,
      ...(value.platform
        ? { platform: value.platform }
        : {}),
      ...(value.search
        ? {
            title: {
              contains: value.search,
              mode: "insensitive"
            }
          }
        : {})
    },
    orderBy: [
      { platform: "asc" },
      { title: "asc" }
    ]
  });

  res.json({
    status: "success",
    data: { games },
    message: "Games fetched successfully"
  });
}));

// ==========================================
// GET /api/games/:id
// ==========================================
router.get("/:id", asyncHandler(async (req, res) => {
  const game = await prisma.game.findFirst({
    where: {
      id: req.params.id,
      isActive: true
    }
  });

  if (!game) {
    return res.status(404).json({
      status: "error",
      data: null,
      message: "Game not found"
    });
  }

  res.json({
    status: "success",
    data: { game },
    message: "Game fetched successfully"
  });
}));

// All management endpoints require OWNER access.
router.use(protect, allowRoles("OWNER"));

// ==========================================
// POST /api/games
// ==========================================
router.post(
  "/",
  validate(gameSchema),
  asyncHandler(async (req, res) => {
    const game = await prisma.game.create({
      data: {
        ...req.body,
        coverUrl: req.body.coverUrl || null
      }
    });

    res.status(201).json({
      status: "success",
      data: { game },
      message: "Game created successfully"
    });
  })
);

// ==========================================
// PATCH /api/games/:id
// ==========================================
router.patch(
  "/:id",
  validate(updateSchema),
  asyncHandler(async (req, res) => {
    const game = await prisma.game.update({
      where: { id: req.params.id },
      data: {
        ...req.body,
        ...(Object.hasOwn(req.body, "coverUrl")
          ? { coverUrl: req.body.coverUrl || null }
          : {})
      }
    });

    res.json({
      status: "success",
      data: { game },
      message: "Game updated successfully"
    });
  })
);

// ==========================================
// DELETE /api/games/:id
// Soft delete so game data is retained
// ==========================================
router.delete(
  "/:id",
  asyncHandler(async (req, res) => {
    await prisma.game.update({
      where: { id: req.params.id },
      data: { isActive: false }
    });

    res.json({
      status: "success",
      data: null,
      message: "Game removed from catalogue"
    });
  })
);

module.exports = router;
