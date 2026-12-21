import std;
import config_toml from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var c = config_toml::Config { .. };
    var e = config_toml::Error { .. };
    for i in 64 {
        config_toml::reset(c);
        assert(config_toml::parse_toml(c, "k0=12", 0, e));
        let text = str("k", i / 8, "=1\nk", i % 8, "=2");
        let ok = config_toml::parse_toml(c, text, 1, e);
        let k = str("k", i % 8);
        let id = config_toml::find_key(c, k);
        law(
            i,
            i / 8 != i % 8,
            ok,
            if ok {
                id >= 0
                    && config_toml::has(c, k)
                    && config_toml::get(c, k) == "2"
                    && config_toml::get_i64(c, k, 0) == 2
                    && c.items[id].line == 2
                    && c.items[id].layer == 1
            } else {
                c.last == 0
                    && config_toml::count(c) == 1
                    && config_toml::get_or(c, "k0", "") == "12"
                    && e.line == 2
                    && e.key[..] == k[..]
            },
        );
    }
}
