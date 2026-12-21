import std;
import config_toml from "..";

fn main() {
    var c = config_toml::Config { .. };
    var e = config_toml::Error { .. };
    assert(config_toml::count(c) == 0 && !config_toml::has(c, "box.x"));
    assert(config_toml::get_or(c, "box.x", "0") == "0" && config_toml::get_i64(c, "box.x", -1) == -1);
    assert(!config_toml::get_bool(c, "box.on", false));

    assert(config_toml::parse_toml(c, "", 0, e) && config_toml::parse_toml(c, "[box]\nx=42\non=true\n", 1, e));
    let j = config_toml::find_key(c, "box.x");
    assert(j >= 0 && c.items[j].value[..] == "42");
    assert(config_toml::has(c, "box.x") && config_toml::get(c, "box.x") == "42");
    assert(config_toml::get_i64(c, "box.x", 0) == 42 && config_toml::get_bool(c, "box.on", false));
    assert(config_toml::parse_toml(c, "a=\"old\"", 2, e));
    assert(!config_toml::parse_toml(c, "a=1\na=2", 3, e) && e.line == 2 && e.key[..] == "a");
    assert(config_toml::get(c, "a") == "old" && config_toml::parse_toml(c, "a='new'", 3, e));
    let ja = config_toml::find_key(c, "a");
    assert(c.items[ja].layer == 3 && c.items[ja].value[..] == "new");
    assert(config_toml::count(c) == 3);

    config_toml::reset(c);
    assert(config_toml::count(c) == 0 && !config_toml::has(c, "a"));
    print("E2E OK");
}
