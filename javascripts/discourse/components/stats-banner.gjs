import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import didInsert from "@ember/render-modifiers/modifiers/did-insert";
import { service } from "@ember/service";
import { trustHTML } from "@ember/template";
import { ajax } from "discourse/lib/ajax";
import { defaultHomepage } from "discourse/lib/utilities";

export default class StatsBanner extends Component {
  @service router;

  @tracked stats;

  get shouldShow() {
    return this.router.currentRouteName === `discovery.${defaultHomepage()}`;
  }

  get displayStats() {
    if (!this.stats) {
      return [];
    }

    const statMap = [
      { key: "topics_count", title: "Topics" },
      { key: "posts_count", title: "Posts" },
      { key: "users_count", title: "Users" },
    ];

    return statMap
      .map((item) => {
        const value = this.stats[item.key];
        if (value !== undefined) {
          return { title: item.title, value };
        }
      })
      .filter(Boolean);
  }

  @action
  async getAboutStats() {
    try {
      const result = await ajax("/about.json");
      this.stats = result.about.stats;
    } catch (error) {
      this.stats = null;
      // eslint-disable-next-line no-console
      console.error("Stats Banner failed to fetch data", error);
    }
  }

  <template>
    {{#if this.shouldShow}}
      <div class="stats-banner__wrapper" {{didInsert this.getAboutStats}}>
        {{#if settings.banner_title}}
          <div class="stats-banner__title">
            {{trustHTML settings.banner_title}}
          </div>
        {{/if}}
        <ul>
          {{#each this.displayStats as |s|}}
            <li>
              <div class="stats-banner__stat">
                <span class="stats-banner__label">{{s.title}}</span>
                <span class="stats-banner__value">{{s.value}}</span>
              </div>
            </li>
          {{/each}}
        </ul>
      </div>
    {{/if}}
  </template>
}
