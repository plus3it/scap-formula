{%- from 'scap/map.jinja' import scap with context %}

manage scap content:
  file.recurse:
    - name: '{{ scap.content.local_dir }}'
    - source: {{ scap.content.source }}
    - makedirs: True
{%- if scap.content.include_pat %}
    - include_pat: {{ scap.content.include_pat | json }}
{%- endif %}
