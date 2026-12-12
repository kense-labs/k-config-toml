import std;
import config_toml from "..";

fn main() {
    var c = config_toml::Config { .. }; var e = config_toml::Error { .. };
    assert(config_toml::parse_toml(c, "", 0, e) && config_toml::parse_toml(c, "[box]\nx=42\n", 1, e));
    let j = config_toml::find_key(c, "box.x"); assert(j >= 0 && c.items[j].value[..] == "42");
    assert(config_toml::parse_toml(c, "a=\"old\"", 2, e));
    assert(!config_toml::parse_toml(c, "a=1\na=2", 3, e) && e.line == 2 && e.key[..] == "a");
    assert(c.items[1].value[..] == "old" && config_toml::parse_toml(c, "a='new'", 3, e));
    assert(c.items[1].layer == 3 && c.items[1].value[..] == "new");
    print("E2E OK");
}
