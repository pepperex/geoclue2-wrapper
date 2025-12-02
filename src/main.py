#!/usr/bin/env python
import os
import sys
from sdbus import DbusInterfaceCommon, dbus_method, dbus_property, sd_bus_open_system
from typing import Tuple


class Manager(
    DbusInterfaceCommon,
    interface_name="org.freedesktop.GeoClue2.Manager",
):
    @dbus_method()
    def get_client(self) -> str:
        raise NotImplemented


class Client(DbusInterfaceCommon, interface_name="org.freedesktop.GeoClue2.Client"):
    @dbus_method()
    def start(self) -> None:
        raise NotImplemented

    @dbus_method()
    def stop(self) -> None:
        raise NotImplemented

    @dbus_property("s")
    def desktop_id(self) -> str:
        raise NotImplemented

    @dbus_property()
    def location(self) -> str:
        raise NotImplemented


class Location(DbusInterfaceCommon, interface_name="org.freedesktop.GeoClue2.Location"):
    @dbus_property()
    def latitude(self) -> float:
        raise NotImplemented

    @dbus_property()
    def longitude(self) -> float:
        raise NotImplemented


geoclue2_service_name = "org.freedesktop.GeoClue2"
desktop_id = "geoclue2-wrapper"


def fetch_location() -> Tuple[float, float]:
    system_bus = sd_bus_open_system()

    manager = Manager(
        bus=system_bus,
        service_name=geoclue2_service_name,
        object_path="/org/freedesktop/GeoClue2/Manager",
    )

    client = Client(
        bus=system_bus,
        service_name=geoclue2_service_name,
        object_path=manager.get_client(),
    )

    client.desktop_id = desktop_id
    client.start()

    location = Location(
        bus=system_bus,
        service_name=geoclue2_service_name,
        object_path=client.location,
    )

    latitude = round(location.latitude, 1)
    longitude = round(location.longitude, 1)

    client.stop()
    system_bus.close()

    return (latitude, longitude)


if __name__ == "__main__":
    (latitude, longitude) = fetch_location()

    program = sys.argv[1]
    args = [program, *sys.argv[2:]]
    env = os.environ | {
        "GEOCLUE2_LATITUDE": str(latitude),
        "GEOCLUE2_LONGITUDE": str(longitude),
    }

    os.execve(program, args, env)
