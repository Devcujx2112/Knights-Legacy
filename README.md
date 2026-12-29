<div align="center">

# ⚔️ Knight's Legacy

**Survive · Slay · Ascend**

Game hành động đi ải cho di động, viết hoàn toàn bằng **Flutter + Flame**.
Điều khiển bằng một ngón tay, tự động tấn công, 15 vũ khí với 15 kỹ năng riêng, 30 ải và 6 boss.

![Flutter](https://img.shields.io/badge/Flutter-3.47.5-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Flame](https://img.shields.io/badge/Flame-1.38-FF6F00)
![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20Android-3DDC84)

</div>

<table align="center">
  <tr>
    <td align="center"><img src="docs/screenshots/home.png" width="190"><br><sub><b>Màn hình chính</b></sub></td>
    <td align="center"><img src="docs/screenshots/campaign.png" width="190"><br><sub><b>Chọn ải</b></sub></td>
    <td align="center"><img src="docs/screenshots/gameplay.png" width="190"><br><sub><b>Kỹ năng Thunderstorm</b></sub></td>
    <td align="center"><img src="docs/screenshots/weapons.png" width="190"><br><sub><b>Bộ sưu tập vũ khí</b></sub></td>
  </tr>
</table>

---

## 📖 Mục lục

- [Giới thiệu](#-giới-thiệu)
- [Cài đặt và chạy](#-cài-đặt-và-chạy)
- [Giao diện](#-giao-diện)
- [Nội dung game](#-nội-dung-game)
- [Cách chỉnh sửa game](#-cách-chỉnh-sửa-game)
- [Cấu trúc thư mục](#-cấu-trúc-thư-mục)
- [Kiến trúc](#-kiến-trúc)
- [Tình trạng hiện tại](#-tình-trạng-hiện-tại)

---

## 🎮 Giới thiệu

Bạn điều khiển một hiệp sĩ vượt qua 6 vùng đất. Mỗi vùng có 5 ải, ải thứ 5 là ải boss.

| | |
|---|---|
| 🕹️ **Điều khiển** | Chạm và kéo ở bất kỳ đâu trên màn hình để di chuyển. Nhân vật tự đánh quái gần nhất. |
| 🔥 **Thanh nộ** | Mỗi đòn trúng quái làm đầy thanh nộ. Khi đầy, bấm nút kỹ năng để tung chiêu riêng của vũ khí đang cầm. |
| 🗡️ **Vũ khí** | Quái rơi vũ khí. Vũ khí hiếm hơn tự được trang bị, vũ khí bằng hoặc kém bậc tự đổi thành vàng. |
| 🏆 **Qua ải** | Diệt hết các đợt quái để thắng. Thắng thì nhận vàng thưởng, giữ vũ khí và mở ải kế tiếp. |
| 💰 **Vàng** | Dùng để mua nhân vật mới trong mục **Heroes**. |
| 💾 **Lưu dữ liệu** | Vàng, nhân vật, vũ khí và tiến trình ải được lưu trên máy. |

> Toàn bộ hình ảnh (nhân vật, quái, vũ khí, bản đồ, hiệu ứng) được **vẽ bằng code** qua `Canvas`.
> Dự án không dùng file ảnh hay asset bên ngoài nào.

---

## 🚀 Cài đặt và chạy

### Yêu cầu

| Công cụ | Phiên bản |
|---|---|
| Flutter | 3.47.5 (Dart 3.13) |
| Xcode | Bản mới, để chạy iOS |
| Android Studio + SDK | Để chạy Android |

Kiểm tra môi trường:

```bash
flutter doctor
```

### Các bước

Tải thư viện:

```bash
flutter pub get
```

Chạy trên thiết bị hoặc máy ảo đang mở:

```bash
flutter run
```

Kiểm tra lỗi code:

```bash
flutter analyze
```

### Build

Build cho iOS Simulator:

```bash
flutter build ios --simulator --debug
```

Build cho iPhone thật (cần ký bằng tài khoản Apple trong Xcode):

```bash
flutter build ios --release
```

Build APK cho Android:

```bash
flutter build apk --release
```

### Ghi chú

- **Dùng fvm:** nếu lệnh `flutter` không có sẵn, thêm Flutter vào PATH trước:
  ```bash
  export PATH=$HOME/fvm/versions/3.47.5/bin:$PATH
  ```
- **VS Code:** mở thư mục dự án và bấm `F5`. File `.vscode/launch.json` có sẵn ba cấu hình Debug, Profile và Release.
- **Lần đầu chạy trên iPhone thật** sẽ chậm vì Xcode phải sao chép dữ liệu hỗ trợ thiết bị. Các lần sau nhanh hơn.
- **Lần đầu build Android** phải tải Gradle (khoảng 235 MB) nên có thể mất nhiều thời gian.
- **Đo hiệu năng** nên chạy ở chế độ profile trên máy thật: `flutter run --profile`.

---

## 🖼️ Giao diện

| Màn hình | Mở từ đâu | Nội dung |
|---|---|---|
| **Màn hình chính** | Khi mở app | Nhân vật đang chọn, số vàng, nút PLAY, HEROES, WEAPON COLLECTION |
| **Campaign** | Nút PLAY | 6 vùng, mỗi vùng 5 ải. Ải có ba trạng thái: đã qua, đang mở, đang khoá |
| **Heroes** | Nút HEROES | Danh sách nhân vật, chỉ số, giá. Mua bằng vàng rồi chọn để chơi |
| **Weapon Collection** | Nút WEAPON COLLECTION | 15 vũ khí kèm chỉ số, kỹ năng và hiệu ứng nguyên tố |
| **Trong trận** | Chọn một ải | Thanh máu, thanh nộ, số ải và đợt quái, số quái đã diệt, vàng, vũ khí đang cầm, nút kỹ năng, thanh máu boss |
| **Tạm dừng** | Nút ⏸ trong trận | Tiếp tục hoặc về màn chọn ải |
| **Thắng ải** | Diệt hết quái | Vàng thưởng, vàng kiếm được, số quái diệt, vũ khí, thời gian, nút sang ải kế |
| **Thua** | Hết máu | Thống kê trận, nút chơi lại |

<table>
  <tr>
    <td align="center"><img src="docs/screenshots/victory.png" width="200"><br><sub><b>Màn thắng ải</b></sub></td>
  </tr>
</table>

Màu sắc và các thành phần giao diện dùng chung nằm ở hai file:

- `lib/shared/theme/app_theme.dart`: bảng màu (vàng kim, nền, khung).
- `lib/shared/widgets/fantasy_widgets.dart`: nút bấm, khung, chữ vàng, nền đốm lửa, ô hiển thị số vàng.

---

## 🗺️ Nội dung game

### 6 vùng đất

| # | Vùng | Quái | Boss |
|---|---|---|---|
| 1 | 🌲 Forgotten Forest | Skeleton, Goblin, Orc | **Orc Warlord** |
| 2 | 🏰 Dark Castle | Skeleton, Orc, Dark Knight | **Dark Lord** |
| 3 | 🏜️ Burning Desert | Goblin, Orc, Demon | **Sand Tyrant** |
| 4 | ❄️ Frozen Kingdom | Skeleton, Shadow Beast, Dark Knight | **Frost Giant** |
| 5 | 🔥 Demon World | Demon, Shadow Beast, Dark Knight | **Demon Lord** |
| 6 | ✨ Divine Realm | Shadow Beast, Dark Knight, Demon | **Fallen Seraph** |

Boss dậm đất gây sát thương vùng, có vòng đỏ cảnh báo trước 1 giây. Dưới 50% máu, boss chạy nhanh hơn và gọi thêm quái.

### 15 vũ khí và kỹ năng

| Bậc | Vũ khí | Loại | Kỹ năng |
|---|---|---|---|
| ⚪ Common | Iron Sword | Kiếm | Sword Wave |
| 🔘 Silver | Steel Saber | Đao | Blade Storm |
| 🔘 Silver | Hunter Spear | Giáo | Piercing Dash |
| 🔘 Silver | War Axe | Rìu | Whirlwind |
| 🟡 Gold | Royal Greatsword | Đại kiếm | World Splitter |
| 🟡 Gold | Golden Dragon Saber | Đao | Golden Dragon |
| 🟡 Gold | Gilded Warhammer | Búa | Earthquake |
| 🔷 Diamond | Frost Hammer | Búa | Glacial Prison |
| 🔷 Diamond | Glacier Spear | Giáo | Frost Barrage |
| 🔷 Diamond | Storm Saber | Đao | Thunder Flash |
| 🟠 Legendary | Blazing Flame Sword | Kiếm | Phoenix Strike |
| 🟠 Legendary | Thunder Axe | Rìu | Thunderstorm |
| 🟠 Legendary | Inferno Greatsword | Đại kiếm | Meteor Fall |
| 🌟 Divine | Heaven's Blade | Đại kiếm | Divine Sword Rain |
| 🌟 Divine | Hammer of Judgment | Búa | Heaven's Judgment |

Nguyên tố của vũ khí thêm hiệu ứng khi trúng đòn: **lửa** đốt theo thời gian, **băng** làm chậm, **sét** lan sang quái gần, **thánh** hồi máu.

### 6 nhân vật

| Nhân vật | Giá | Điểm mạnh |
|---|---|---|
| Knight | Miễn phí | Cân bằng |
| Dark Knight | 300 | Sát thương +20%, chí mạng +5% |
| Paladin | 800 | Máu +40%, sát thương +5% |
| Berserker | 1500 | Tốc đánh +35%, sát thương +15%, chạy +10%, máu −10% |
| Holy Guardian | 3000 | Máu +80%, sát thương +15% |
| Dragon Knight | 6000 | Sát thương +45%, máu +30%, chí mạng +10%, tốc đánh và chạy +10% |

---

## 🛠️ Cách chỉnh sửa game

Hầu hết con số nằm trong `lib/data/configs/`. Sửa xong bấm **hot restart** (`Shift + R` trong terminal đang chạy `flutter run`) để thấy thay đổi.

### Bảng tra nhanh

| Muốn sửa | File | Chỗ sửa |
|---|---|---|
| Tỉ lệ rơi vũ khí, bình máu (chỉnh nhanh) | `data/configs/enemy_config.dart` | `DropTuning.weaponMult`, `DropTuning.potionMult` |
| Tỉ lệ rơi theo từng loại quái | `data/configs/enemy_config.dart` | `coinChance`, `coinMin`, `coinMax`, `weaponChance`, `potionChance` |
| Máu, sát thương, tốc độ của quái và boss | `data/configs/enemy_config.dart` | `maxHp`, `damage`, `speed`, `attackCooldown` |
| Độ hiếm khi rơi vũ khí | `data/configs/weapon_config.dart` | Số cuối mỗi dòng trong `enum WeaponRarity` |
| Sát thương theo bậc và theo loại vũ khí | `data/configs/weapon_config.dart` | `WeaponRarity`, `WeaponType` |
| Thêm, sửa vũ khí | `data/configs/weapon_config.dart` | Danh sách `Weapons.all` |
| Giá và chỉ số nhân vật | `data/configs/character_config.dart` | `price`, `hp`, `damage`, `attackSpeed`, `moveSpeed`, `crit` |
| Độ khó, số đợt, số quái, vàng thưởng mỗi ải | `data/configs/stage_config.dart` | Lớp `StageDef` |
| Quái, boss, màu bản đồ của từng vùng | `data/configs/stage_config.dart` | Danh sách `Stages.chapters` |
| Chỉ số gốc của người chơi | `game/components/player/player.dart` | Máu 100, sát thương 14, hồi chiêu 0,55 giây, tốc độ 190 |
| Lượng máu bình máu hồi | `game/systems/loot_system.dart` | `p.heal(25)` |
| Tốc độ đầy thanh nộ | `game/systems/skill_system.dart` | `ragePerHit = 0.06` |
| Đòn dậm đất của boss | `game/components/enemies/enemy.dart` | `slamRadius`, `slamWindup` |
| Hình dáng nhân vật và quái | `game/rendering/humanoid_painter.dart` | Hàm `paint` |
| Hình dáng vũ khí | `game/rendering/weapon_painter.dart` | Theo từng `WeaponType` |
| Hiệu ứng từng kỹ năng | `game/components/skills/` | Mỗi kỹ năng một file |

Mọi đường dẫn trong bảng tính từ thư mục `lib/`.

### Ví dụ 1: đưa tỉ lệ rơi về mức gốc

Hiện tỉ lệ rơi đang được **tăng tạm thời** để dễ thử vũ khí. Mở `lib/data/configs/enemy_config.dart`:

```dart
class DropTuning {
  static const double weaponMult = 5.0;   // đặt 1.0 để về mức gốc
  static const double potionMult = 4.0;   // đặt 1.0 để về mức gốc
}
```

Tỉ lệ thực tế bằng tỉ lệ gốc của quái nhân với hệ số này. Ví dụ Skeleton có `weaponChance: 0.06`, nhân 5 thành 30%.

### Ví dụ 2: đổi giá nhân vật

Mở `lib/data/configs/character_config.dart`, tìm nhân vật theo `id` rồi sửa `price`:

```dart
id: 'dark_knight',
price: 300,        // đổi thành giá mới
damage: 1.2,       // 1.0 là mức gốc, 1.2 là +20%
```

### Ví dụ 3: chỉnh độ khó của ải

Mở `lib/data/configs/stage_config.dart`, trong lớp `StageDef`:

```dart
int get waves => const [3, 3, 4, 4, 5][index];          // số đợt của ải 1 đến 5
double get hpScale => 1.3 * (1 + global * 0.2);         // máu quái tăng theo ải
double get damageScale => 1 + global * 0.06;            // sát thương quái tăng theo ải
int enemiesInWave(int wave) => (7 + wave * 2 + global ~/ 3).clamp(6, 26);
int get reward => (40 + global * 15) * (isBoss ? 3 : 1); // vàng thưởng
```

`global` là số thứ tự ải tính từ 0 (ải 1-1 là 0, ải 6-5 là 29).

### Ví dụ 4: thêm một vũ khí mới

Thêm một mục vào `Weapons.all` trong `lib/data/configs/weapon_config.dart`, chép từ một vũ khí có sẵn rồi đổi `id`, `name`, `type`, `rarity`, `element` và `skill`. Vũ khí mới tự xuất hiện trong bảng rơi đồ và màn Weapon Collection.

### Xoá dữ liệu lưu để chơi lại từ đầu

Gỡ app khỏi máy rồi cài lại. Dữ liệu lưu bằng `SharedPreferences` nên sẽ mất theo app.

---

## 📁 Cấu trúc thư mục

```
lib/
├── main.dart                    Khởi động, khoá màn hình dọc, nạp dữ liệu lưu
├── app/                         App gốc và bảng điều hướng (routes)
├── data/configs/                ⭐ Toàn bộ số liệu cân bằng game
│   ├── character_config.dart      Nhân vật và giá
│   ├── enemy_config.dart          Quái, boss, tỉ lệ rơi
│   ├── stage_config.dart          Vùng, ải, độ khó, màu bản đồ
│   └── weapon_config.dart         Vũ khí, bậc hiếm, nguyên tố, kỹ năng
├── features/                    Các màn hình Flutter
│   ├── home/                      Màn hình chính
│   ├── stages/                    Chọn ải
│   ├── character/                 Cửa hàng nhân vật
│   ├── inventory/                 Bộ sưu tập vũ khí
│   └── gameplay/                  HUD, tạm dừng, thắng, thua
├── game/                        Phần game chạy bằng Flame
│   ├── knight_game.dart           Lớp game gốc
│   ├── components/                Người chơi, quái, vật phẩm rơi, hiệu ứng, kỹ năng
│   ├── systems/                   Chiến đấu, đợt quái, rơi đồ, nộ và kỹ năng
│   ├── rendering/                 Code vẽ nhân vật và vũ khí
│   ├── world/                     Bản đồ và vật trang trí
│   ├── input/                     Cần điều khiển ảo
│   └── managers/                  Bộ tái sử dụng đối tượng quái
├── services/save_service.dart   Lưu và đọc dữ liệu trên máy
└── shared/                      Màu sắc và widget dùng chung
```

---

## 🧱 Kiến trúc

- **Flame lo phần chơi:** vòng lặp game, camera bám theo nhân vật, thứ tự vẽ theo trục dọc, nhận thao tác chạm.
- **Flutter lo giao diện:** menu, HUD và các bảng thông báo là widget Flutter phủ lên trên game.
- **Kết nối hai phần:** game công bố trạng thái (máu, nộ, vàng, đợt quái, máu boss) qua `ValueNotifier`. HUD chỉ vẽ lại phần có giá trị thay đổi, không gọi `setState` theo từng khung hình.
- **Tái sử dụng đối tượng:** quái và vật phẩm rơi được lấy từ một bộ chứa và trả lại khi xong, để giảm cấp phát bộ nhớ.
- **Tách dữ liệu khỏi logic:** số liệu nằm trong `data/configs/`, nên chỉnh cân bằng không cần đụng vào code xử lý.

**Thư viện:** `flame`, `flame_audio` (đã cài, chưa dùng), `shared_preferences`.

---

## 📌 Tình trạng hiện tại

**Đã có**

- 30 ải trong 6 vùng, 6 loại quái, 6 boss
- 15 vũ khí thuộc 6 loại và 6 bậc hiếm, mỗi vũ khí một kỹ năng riêng
- 6 nhân vật mua bằng vàng
- Lưu vàng, nhân vật, vũ khí và tiến trình

**Chưa có hoặc cần lưu ý**

- Chưa có âm thanh và nhạc nền.
- Tỉ lệ rơi vũ khí và bình máu đang tăng tạm thời nên game dễ hơn dự kiến (xem [Ví dụ 1](#ví-dụ-1-đưa-tỉ-lệ-rơi-về-mức-gốc)).
- Boss và các vùng 2 đến 6 chưa được chơi thử đầy đủ; độ khó các ải sau chưa được cân chỉnh.
- Chưa đo tốc độ khung hình trên máy thật.
- Bản Android chưa được build lại kể từ giai đoạn đầu.
- Chưa có màn Settings, nâng cấp chỉ số vĩnh viễn và hệ thống thành thạo vũ khí.
- Tên app và icon vẫn là mặc định của Flutter; chữ trong game là tiếng Anh.
- Ảnh chụp kỹ năng Thunderstorm ở đầu trang là từ bản trước khi có chế độ đi ải, nên HUD trong ảnh hơi khác bản hiện tại.

---

<div align="center">
<sub>Viết bằng Flutter và Flame · Không dùng asset có bản quyền</sub>
</div>
