{% component crate(name,gh='') %}
📦 [{{ name }}](https://lib.rs/crates/{{ name }}) [![crates.io](https://img.shields.io/crates/v/{{ name }}?labelColor=blue&color=darkblue)](https://crates.io/crates/{{ name }}){% if gh %} <a href="https://github.com/{{ gh }}" alt="GitHub"><i class="lni lni-github"></i></a>{% endif %}{% if body %} {{ body }}{% endif %}
{% endcomponent crate %}
