{{/*
georchestra.storage.claimName

Returns the PersistentVolumeClaim name for a given storage key.

If `georchestra.storage.<key>.existingClaim` is set, it is returned as-is (it must
already be a valid Kubernetes PVC name).

Otherwise, returns the chart-managed PVC name using a DNS-1123 compatible form
of the storage key (underscores are replaced with dashes):
  <release-fullname>-<storage-key-with-dashes>
*/}}
{{- define "georchestra.storage.claimName" -}}
{{- $root := index . 0 -}}
{{- $key  := index . 1 -}}
{{- $s := get $root.Values.georchestra.storage $key | default dict -}}
{{- $defaultName := printf "%s-%s" (include "georchestra.fullname" $root) (replace "_" "-" $key) -}}
{{- default $defaultName $s.existingClaim -}}
{{- end -}}

{{/*
georchestra.storage.annotations

Returns the annotations of a chart-managed PersistentVolumeClaim, given its
`georchestra.storage.<key>` block.

`helm.sh/resource-policy: keep` tells Helm not to delete the PVC on uninstall or
when the component is disabled. Helm only reads it as an annotation, not as a label.
User-supplied annotations win on conflict.
*/}}
{{- define "georchestra.storage.annotations" -}}
{{- merge (dict) (.annotations | default dict) (dict "helm.sh/resource-policy" "keep") | toYaml -}}
{{- end -}}
