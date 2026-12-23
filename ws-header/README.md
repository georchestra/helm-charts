# ws-header

Helm chart for the [geOrchestra header](https://github.com/georchestra/header) web component. It serves `header.js`, along with your own configuration and stylesheet, under `/config/`.

```yaml
files:
  config.json: |
    { "config": { "stylesheet": "/config/georchestra.css" } }
  georchestra.css: |
    header { --georchestra-header-primary: #e20714; }
ingress:
  enabled: true
  host: georchestra.example.org
```

Then, in `default.properties` of the datadir:

```properties
headerScript=/config/header.js
headerConfigFile=/config/config.json
georchestraStylesheet=/config/georchestra.css
```

This chart is not related to the `header` webapp of the `georchestra` chart, which is the legacy header.
