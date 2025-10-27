#ifndef VEILGUARD_OVERLAY_HPP
#define VEILGUARD_OVERLAY_HPP

#include <string>

namespace veilguard {
    void show_overlay();
    void show_overlay_on_screen(int screen_index);
    void show_overlay_for_app(const std::string& app_name);
    void hide_overlay();
    int get_screen_for_app(const std::string& app_name);
    void update_overlay_position(const std::string& app_name);
}

#endif
