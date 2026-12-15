# protect API - endpoint catalog
base: https://api.ui.com/v1/connector/consoles/{consoleId}/proxy/protect/integration , https://{consoleIP}/proxy/protect/integration 
| Method | Path | Summary | Body | Params |
|---|---|---|---|---|
| GET | `/v1/alarm-hubs` | Get all alarm hubs | False | : |
| GET | `/v1/alarm-hubs/{id}` | Get alarm hub details | False | id:path |
| PATCH | `/v1/alarm-hubs/{id}` | Patch alarm hub settings | True | id:path |
| POST | `/v1/alarm-hubs/{id}/outputs/{outputId}/trigger` | Trigger alarm hub output | True | id:path,outputId:path |
| POST | `/v1/alarm-manager/webhook/{id}` | Send a webhook to the alarm manager | False | id:path |
| GET | `/v1/arm-profiles` | Get all arm profiles | False | : |
| POST | `/v1/arm-profiles` | Create arm profile | True | : |
| DELETE | `/v1/arm-profiles/{id}` | Delete arm profile | False | id:path |
| PATCH | `/v1/arm-profiles/{id}` | Update arm profile | True | id:path |
| POST | `/v1/arm-profiles/disable` | Disable arm alarm | False | : |
| POST | `/v1/arm-profiles/enable` | Enable arm alarm | False | : |
| PATCH | `/v1/arm-profiles/settings` | Set current arm profile | True | : |
| GET | `/v1/bridges` | Get all bridges | False | : |
| GET | `/v1/bridges/{id}` | Get bridge details | False | id:path |
| PATCH | `/v1/bridges/{id}` | Patch bridge settings | True | id:path |
| GET | `/v1/cameras` | Get all cameras | False | : |
| GET | `/v1/cameras/{id}` | Get camera details | False | id:path |
| PATCH | `/v1/cameras/{id}` | Patch camera settings | True | id:path |
| POST | `/v1/cameras/{id}/disable-mic-permanently` | Permanently disable camera microphone | False | id:path |
| POST | `/v1/cameras/{id}/ptz/goto/{slot}` | Move PTZ camera to preset | False | id:path,slot:path |
| POST | `/v1/cameras/{id}/ptz/patrol/start/{slot}` | Start a camera PTZ patrol | False | id:path,slot:path |
| POST | `/v1/cameras/{id}/ptz/patrol/stop` | Stop active camera PTZ patrol | False | id:path |
| DELETE | `/v1/cameras/{id}/rtsps-stream` | Delete camera RTSPS stream | False | id:path,qualities:query |
| GET | `/v1/cameras/{id}/rtsps-stream` | Get RTSPS streams for camera | False | id:path |
| POST | `/v1/cameras/{id}/rtsps-stream` | Create RTSPS streams for camera | True | id:path |
| GET | `/v1/cameras/{id}/snapshot` | Get camera snapshot | False | id:path,channel:query,highQuality:query |
| POST | `/v1/cameras/{id}/talkback-session` | Create talkback session for camera | False | id:path |
| GET | `/v1/chimes` | Get all chimes | False | : |
| GET | `/v1/chimes/{id}` | Get chime details | False | id:path |
| PATCH | `/v1/chimes/{id}` | Patch chime settings | True | id:path |
| GET | `/v1/external/arm-profiles` | Get external arm profiles | False | : |
| POST | `/v1/external/arm-profiles` | Create an external arm profile | True | : |
| DELETE | `/v1/external/arm-profiles/{id}` | Delete an external arm profile | False | id:path |
| GET | `/v1/external/arm-profiles/{id}` | Get an external arm profile | False | id:path |
| PATCH | `/v1/external/arm-profiles/{id}` | Update an external arm profile | True | id:path |
| POST | `/v1/external/arm-profiles/{id}/actions/arm` | Arm an external arm profile | False | id:path |
| POST | `/v1/external/arm-profiles/{id}/actions/disarm` | Disarm an external arm profile | False | id:path |
| GET | `/v1/files/{fileType}` | Get device asset files | False | fileType:path |
| POST | `/v1/files/{fileType}` | Upload device asset file | True | fileType:path |
| GET | `/v1/fobs` | Get all fobs | False | : |
| GET | `/v1/fobs/{id}` | Get fob details | False | id:path |
| PATCH | `/v1/fobs/{id}` | Patch fob settings | True | id:path |
| GET | `/v1/lights` | Get all lights | False | : |
| GET | `/v1/lights/{id}` | Get light details | False | id:path |
| PATCH | `/v1/lights/{id}` | Patch light settings | True | id:path |
| GET | `/v1/link-stations` | Get all link stations | False | : |
| GET | `/v1/link-stations/{id}` | Get link station details | False | id:path |
| PATCH | `/v1/link-stations/{id}` | Patch link station settings | True | id:path |
| GET | `/v1/liveviews` | Get all live views | False | : |
| POST | `/v1/liveviews` | Create live view | True | : |
| GET | `/v1/liveviews/{id}` | Get live view details | False | id:path |
| PATCH | `/v1/liveviews/{id}` | Patch live view configuration | True | id:path |
| GET | `/v1/meta/info` | Get application information | False | : |
| GET | `/v1/nvrs` | Get NVR details | False | : |
| POST | `/v1/pos/cameras/{id}/transactions` | Ingest a POS transaction | True | id:path |
| GET | `/v1/relays` | Get all relays | False | : |
| GET | `/v1/relays/{id}` | Get relay details | False | id:path |
| PATCH | `/v1/relays/{id}` | Patch relay settings | True | id:path |
| POST | `/v1/relays/{id}/outputs/{outputId}/activate` | Activate relay output | True | id:path,outputId:path |
| GET | `/v1/sensors` | Get all sensors | False | : |
| GET | `/v1/sensors/{id}` | Get sensor details | False | id:path |
| PATCH | `/v1/sensors/{id}` | Patch sensor settings | True | id:path |
| GET | `/v1/sirens` | Get all sirens | False | : |
| GET | `/v1/sirens/{id}` | Get siren details | False | id:path |
| PATCH | `/v1/sirens/{id}` | Patch siren settings | True | id:path |
| POST | `/v1/sirens/{id}/play` | Play siren | True | id:path |
| POST | `/v1/sirens/{id}/stop` | Stop siren | False | id:path |
| POST | `/v1/sirens/{id}/test-sound` | Test siren sound | True | id:path |
| GET | `/v1/speakers` | Get all speakers | False | : |
| GET | `/v1/speakers/{id}` | Get speaker details | False | id:path |
| PATCH | `/v1/speakers/{id}` | Patch speaker settings | True | id:path |
| POST | `/v1/speakers/{id}/stop-siren` | Stop speaker siren | False | id:path |
| POST | `/v1/speakers/{id}/test-sound` | Test speaker sound | True | id:path |
| GET | `/v1/subscribe/devices` | Get update messages about devices | False | : |
| GET | `/v1/subscribe/events` | Get Protect event messages | False | : |
| GET | `/v1/subscribe/updates` | Get update messages for selected models | False | modelKeys:query |
| GET | `/v1/ulp-users` | Get all identity users | False | : |
| GET | `/v1/ulp-users/{id}` | Get identity user details | False | id:path |
| GET | `/v1/users` | Get all users | False | : |
| GET | `/v1/users/{id}` | Get user details | False | id:path |
| GET | `/v1/viewers` | Get all viewers | False | : |
| GET | `/v1/viewers/{id}` | Get viewer details | False | id:path |
| PATCH | `/v1/viewers/{id}` | Patch viewer settings | True | id:path |
