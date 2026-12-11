import { Menu } from 'ember-primitives';

<template>
  <button type="button" id="before">Before</button>
  <Menu as |menu|>
    <menu.Trigger id="menu-trigger">Actions</menu.Trigger>
    <menu.Content id="menu-content" as |c|>
      <c.Item>One</c.Item>
      <c.Item>Two</c.Item>
    </menu.Content>
  </Menu>
  <button type="button" id="after">After</button>
</template>
