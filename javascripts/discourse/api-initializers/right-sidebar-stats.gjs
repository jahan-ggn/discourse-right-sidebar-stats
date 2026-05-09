import { apiInitializer } from "discourse/lib/api";
import StatsBanner from "../components/stats-banner";

export default apiInitializer((api) => {
  api.renderInOutlet("below-right-sidebar-blocks", StatsBanner);
});
