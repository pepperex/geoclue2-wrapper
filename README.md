# geoclue2-wrapper

`geoclue2-wrapper` is a simple wrapper which provides other programs oneshot-location via environment variables `GEOCLUE2_LATITUDE` and `GEOCLUE2_LONGITUDE`.

## Usage

`wlsunset-geoclue2-wrapper [programs] ...[args]`

## Examples

### Greeting

```shell
geoclue2-wrapper /nix/store/rlq03x4cwf8zn73hxaxnx0zn5q9kifls-bash-5.3p3/bin/bash -c 'echo $GEOCLUE2_LATITUDE $GEOCLUE2_LONGITUDE'
```

### wlsunset

```shell
geoclue2-wrapper /nix/store/rlq03x4cwf8zn73hxaxnx0zn5q9kifls-bash-5.3p3/bin/bash -c 'exec /nix/store/d9rvy32gs2ahgjvi0jn6y0i7i7h3x5zn-wlsunset-0.4.0/bin/wlsunset -l $GEOCLUE2_LATITUDE -L $GEOCLUE2_LONGITUDE'
```

