# 🌙 Jade Moon

**Jade Moon** is a 2D fantasy visual novel adventure game developed using **Godot Engine**. Set in a world inspired by East Asian and Middle Eastern cultures, the game combines interactive storytelling, exploration, meaningful player choices, and mineral-related minigames.

Players experience a branching narrative where their decisions influence character relationships, story progression, and multiple possible endings.

## 🎮 Game Overview

| Information          | Details                                                |
| -------------------- | ------------------------------------------------------ |
| **Title**            | Jade Moon                                              |
| **Genre**            | Visual Novel, Slice of Life, Drama, Fantasy, Adventure |
| **Engine**           | Godot Engine 4                                         |
| **Language**         | GDScript                                               |
| **Platform**         | PC, Android, iOS (Target)                              |
| **Game Mode**        | Single-player                                          |
| **Development Team** | Group 2                                                |
| **Status**           | In Development                                         |

## 📖 Story

The story follows **Aluca**, a young traveler who explores different nations alongside his companion, **Luna**.

During their visit to **Zhong Hua Harbor**, they discover a mineral and gemstone competition held as part of the Jade Moon Festival. Although initially uninterested, Aluca eventually agrees to participate after learning about the valuable rewards.

However, Aluca lacks the expertise required to identify rare minerals. With the help of **Yin Hua**, he sets out to find **Yang Yixiao**, a gifted mineral specialist who studies at Zhong Hua's College of Economics. After completing an exchange at Levant Akademiya, she often returns to its library to study.

What begins as a simple competition soon becomes a journey of self-discovery, trust, and personal growth as Aluca helps Yixiao overcome her past failures and regain confidence in her abilities.

**Every choice matters.**

The decisions players make throughout the story can change character relationships, unlock different events, and ultimately lead to one of four possible endings.

## ✨ Key Features

### Branching Narrative

- Experience a choice-driven story with multiple paths.
- Make meaningful decisions that influence character relationships.
- Unlock different events based on previous choices.
- Discover four possible endings.

### Interactive Exploration

- Explore fantasy locations through point-and-click interactions.
- Visit Zhong Hua Harbor, Levant Akademiya, and other locations.
- Interact with characters, objects, and environmental elements.
- Discover information and clues throughout the journey.

### Mineral Minigames

- Discover and collect various minerals and gemstones.
- Clean mineral specimens through interactive activities.
- Examine minerals to identify their characteristics.
- Practice mineral identification to support story progression.

### Character Interaction

- Meet characters with unique personalities and backgrounds.
- Experience conversations through a visual novel dialogue system.
- Develop relationships through dialogue and decisions.
- Help Yixiao regain her confidence.

### Inventory & Collectibles

- Collect mineral specimens and important items.
- Store research notes, documents, and story-related objects.
- Review discovered information during the adventure.

## 👥 Characters

| Character          | Description                                                                                     |
| ------------------ | ----------------------------------------------------------------------------------------------- |
| **Aluca**          | The main protagonist, a traveler known for adaptability, observation, and problem-solving.      |
| **Luna**           | Aluca's longtime traveling companion who provides encouragement and support.                    |
| **Yixiao**         | A Zhong Hua college student and gifted mineral specialist, formerly an exchange student at Levant Akademiya, struggling with her confidence after a past failure. |
| **Yin Hua**        | A respected legal advisor who introduces Aluca to the mineral competition.                      |
| **Zephyr**         | A student at Levant Akademiya and a friend of Yixiao.                                           |
| **Zenith**         | A professor at Levant Akademiya who helps Aluca during his journey.                             |
| **Master Gyou-Li** | A renowned mineral expert whose past conflict with Yixiao plays an important role in the story. |

## 🛠️ Technology Stack

- **Game Engine:** Godot Engine 4
- **Programming Language:** GDScript
- **Version Control:** Git
- **Repository Hosting:** GitHub
- **Art Tools:** IbisPaint

## 📁 Project Structure

The project is organized into modular directories to simplify development and collaboration.

| Directory    | Purpose                                                               |
| ------------ | --------------------------------------------------------------------- |
| `addons/`    | Third-party Godot plugins and extensions                              |
| `autoload/`  | Global managers and persistent game systems                           |
| `assets/`    | Character sprites, backgrounds, minerals, audio, fonts, and UI assets |
| `scenes/`    | Godot scenes for gameplay, menus, dialogue, and minigames             |
| `scripts/`   | GDScript gameplay logic and reusable systems                          |
| `data/`      | Dialogue, character information, mineral definitions, and story data  |
| `resources/` | Reusable Godot resources and themes                                   |
| `docs/`      | Game design documents, scripts, and development guidelines            |

The directory structure may evolve throughout development.

## 🚀 Getting Started

### Prerequisites

Before running the project, make sure you have:

- [Godot Engine 4](https://godotengine.org/download)
- [Git](https://git-scm.com/downloads)

### Installation

**1. Clone the repository**

`git clone https://github.com/BlastTea/JadeMoon.git`

**2. Navigate to the project directory**

`cd JadeMoon`

**3. Open the project in Godot**

- Launch Godot Engine.
- Click **Import**.
- Select the `project.godot` file.
- Open the project.

**4. Run the game**

Press **F5** or click the **Run Project** button in the Godot editor.

## 🤝 Contributing

This project is developed collaboratively. Team members are encouraged to contribute through Git branches and pull requests.

### Development Workflow

**1. Update your local repository**

`git checkout master`

`git pull origin master`

**2. Create a feature branch**

`git checkout -b feature/your-feature-name`

**3. Make your changes**

Implement your feature, fix bugs, or add assets while following the project's organization and naming conventions.

**4. Commit your changes**

`git add .`

`git commit -m "feat: describe your changes"`

**5. Push your branch**

`git push -u origin feature/your-feature-name`

**6. Open a Pull Request**

Create a Pull Request on GitHub to merge your changes into the `master` branch after review.

### Contribution Guidelines

- Use `snake_case` for file and directory names.
- Follow Godot's GDScript style conventions.
- Keep scripts modular and maintainable.
- Avoid unnecessary changes to unrelated files.
- Do not commit generated `.godot/` cache files.
- Coordinate before modifying shared scenes or resources.
- Use descriptive commit messages.
- Test your changes before submitting a Pull Request.
- Do not push unfinished or experimental features directly to `master`.

### Commit Message Convention

We recommend using [Conventional Commits](https://www.conventionalcommits.org/).

| Prefix      | Description                                       |
| ----------- | ------------------------------------------------- |
| `feat:`     | New features or gameplay mechanics                |
| `fix:`      | Bug fixes                                         |
| `refactor:` | Code restructuring without changing functionality |
| `docs:`     | Documentation updates                             |
| `style:`    | Code formatting changes                           |
| `assets:`   | New or updated game assets                        |
| `chore:`    | Maintenance and configuration changes             |

Examples:

- `feat: add mineral cleaning minigame`
- `feat: implement branching dialogue system`
- `assets: add clear quartz sprites`
- `fix: resolve dialogue progression issue`
- `docs: update project README`

## 🗺️ Development Roadmap

- [ ] Main menu and navigation
- [ ] Visual novel dialogue system
- [ ] Branching dialogue and decision tracking
- [ ] Interactive location exploration
- [ ] Character sprites and expressions
- [ ] Mineral collection system
- [ ] Mineral cleaning minigame
- [ ] Mineral identification minigame
- [ ] Inventory system
- [ ] Save and load system
- [ ] Multiple ending implementation
- [ ] Audio and sound effects
- [ ] UI polishing
- [ ] Testing and optimization
- [ ] PC and mobile deployment

*Roadmap items are planned development goals and may change as the project evolves.*

## 📚 Documentation

Game design documents, story scripts, asset guidelines, and other development references are maintained in the `docs/` directory.

## 📜 License

No public license has been specified for this project. Permission is required from the project maintainers before redistributing or reusing its source code or assets.

---

**Jade Moon** — *Every Choice Shapes Your Story.*

Developed by **Group 2** using Godot Engine.
