export default {
  resource: "admin.adminPlugins",
  path: "/plugins",
  map() {
    this.route("group-flair-auto-assign");
  },
};
