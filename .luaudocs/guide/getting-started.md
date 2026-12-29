---
title: Getting Started
sidebar_position: 1
---

# Getting Started

This guide builds a small plugin with Jiǎn that changes the transparency of the parts you have selected. You'll need [Pesde](https://pesde.dev) to install packages and [Rojo](https://rojo.space) to build the plugin.

## Install Jiǎn and Seam

Jiǎn is made with [Seam](https://github.com/MiaGobble/Seam), so your plugin needs both. In an empty folder, run `pesde init` and pick `roblox` as the target. Then add the packages:

```sh
pesde add miagobble/jian --alias Jian
pesde add miagobble/seam --alias Seam
pesde install
```

::: warning
Keep the `Seam` alias. Jiǎn searches your plugin for a module with that exact name, and without the alias, Pesde calls it `seam`. You'd get the error "Jian requires Seam to be in plugin directory".
:::

## Set up the project

Create `default.project.json`, which puts the packages next to your code:

```json
{
  "name": "PartFader",
  "tree": {
    "$path": "src",

    "Packages": {
      "$path": "roblox_packages"
    }
  }
}
```

Next, we'll [open a widget](/guide/open-a-widget).
