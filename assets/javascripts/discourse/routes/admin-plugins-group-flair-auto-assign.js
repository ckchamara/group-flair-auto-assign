import Route from "@ember/routing/route";

export default class AdminPluginsGroupFlairAutoAssignRoute extends Route {
  model() {
    return {};
  }

  setupController(controller, model) {
    super.setupController(controller, model);
    controller.loadConfiguredGroups();
  }
}
