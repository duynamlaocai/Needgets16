import SwiftUI
import UIKit

enum ArtCategory: String, CaseIterable, Identifiable {
    case all = "Tất cả"
    case vietnam = "Việt Nam"
    case dreamy = "Mơ màng"
    case animeSky = "Trời anime"
    case woodcut = "Tranh khắc"
    case fengShui = "Phong thủy"
    case fortune = "Tài lộc"
    case pets = "Thú cưng"

    var id: String { rawValue }
}

private final class ArtImageCache {
    static let shared = ArtImageCache()
    let thumbs = NSCache<NSString, UIImage>()
    let full = NSCache<NSString, UIImage>()

    private init() {
        thumbs.countLimit = 100
        full.countLimit = 4
    }
}

struct ArtWallpaperItem: Identifiable, Hashable {
    let id: String
    let fileName: String
    let title: String
    let category: ArtCategory
    let isDarkText: Bool

    private func fileURL() -> URL? {
        let base = (fileName as NSString).deletingPathExtension
        let ext = (fileName as NSString).pathExtension
        if let url = Bundle.main.url(forResource: base, withExtension: ext, subdirectory: "ArtWallpapers") {
            return url
        }
        return Bundle.main.url(forResource: base, withExtension: ext)
    }

    func loadThumbnail() -> UIImage? {
        let key = fileName as NSString
        if let cached = ArtImageCache.shared.thumbs.object(forKey: key) {
            return cached
        }
        guard let url = fileURL(), let img = UIImage(contentsOfFile: url.path) else { return nil }
        let thumb = img.preparingThumbnail(of: CGSize(width: 160, height: 240)) ?? img
        ArtImageCache.shared.thumbs.setObject(thumb, forKey: key)
        return thumb
    }

    func loadImage() -> UIImage? {
        let key = fileName as NSString
        if let cached = ArtImageCache.shared.full.object(forKey: key) {
            return cached
        }
        guard let url = fileURL(), let img = UIImage(contentsOfFile: url.path) else { return nil }
        ArtImageCache.shared.full.setObject(img, forKey: key)
        return img
    }
}

enum ArtWallpaperCatalog {
    static let all: [ArtWallpaperItem] = {
        var items: [ArtWallpaperItem] = [
            // Việt Nam
            ArtWallpaperItem(id: "ha-long-ink", fileName: "ha-long-ink.jpg", title: "Hạ Long thủy mặc", category: .vietnam, isDarkText: true),
            ArtWallpaperItem(id: "vn-01", fileName: "vn-01.jpg", title: "Ruộng bậc thang", category: .vietnam, isDarkText: true),
            ArtWallpaperItem(id: "hoi-an-night", fileName: "hoi-an-night.jpg", title: "Đêm Hội An", category: .vietnam, isDarkText: false),
            ArtWallpaperItem(id: "vn-02", fileName: "vn-02.jpg", title: "Phố cổ bình minh", category: .vietnam, isDarkText: false),
            ArtWallpaperItem(id: "vn-03", fileName: "vn-03.jpg", title: "Non nước Việt Nam", category: .vietnam, isDarkText: true),
            ArtWallpaperItem(id: "vn-04", fileName: "vn-04.jpg", title: "Hoàng hôn sông Hương", category: .vietnam, isDarkText: false),
            ArtWallpaperItem(id: "vn-05", fileName: "vn-05.jpg", title: "Chiều quê yên bình", category: .vietnam, isDarkText: true),
            ArtWallpaperItem(id: "vn-06", fileName: "vn-06.jpg", title: "Đầm sen mùa hạ", category: .vietnam, isDarkText: false),
            ArtWallpaperItem(id: "vn-07", fileName: "vn-07.jpg", title: "Vịnh xanh tĩnh lặng", category: .vietnam, isDarkText: false),
            ArtWallpaperItem(id: "vn-08", fileName: "vn-08.jpg", title: "Núi rừng Tây Bắc", category: .vietnam, isDarkText: false),
            ArtWallpaperItem(id: "vn-09", fileName: "vn-09.jpg", title: "Sương sớm Đà Lạt", category: .vietnam, isDarkText: true),
            ArtWallpaperItem(id: "vn-10", fileName: "vn-10.jpg", title: "Mùa vàng quê hương", category: .vietnam, isDarkText: true),
            ArtWallpaperItem(id: "diep-paper", fileName: "diep-paper.jpg", title: "Giấy điệp cổ truyền", category: .vietnam, isDarkText: true),
            ArtWallpaperItem(id: "lixi-01", fileName: "lixi-01.jpg", title: "Lì xì đầu xuân", category: .vietnam, isDarkText: false),
            ArtWallpaperItem(id: "lixi-02", fileName: "lixi-02.jpg", title: "Tết sum vầy", category: .vietnam, isDarkText: false),
            ArtWallpaperItem(id: "lixi-03", fileName: "lixi-03.jpg", title: "Phúc lộc an khang", category: .vietnam, isDarkText: false),
            ArtWallpaperItem(id: "lixi-04", fileName: "lixi-04.jpg", title: "Mai đào khoe sắc", category: .vietnam, isDarkText: false),

            // Mơ màng
            ArtWallpaperItem(id: "cotton-candy", fileName: "cotton-candy.jpg", title: "Trời kẹo bông", category: .dreamy, isDarkText: false),
            ArtWallpaperItem(id: "comet-dusk", fileName: "comet-dusk.jpg", title: "Sao chổi hoàng hôn", category: .dreamy, isDarkText: false),
            ArtWallpaperItem(id: "dark-moon", fileName: "dark-moon.jpg", title: "Trăng khuya tối giản", category: .dreamy, isDarkText: false),
        ]

        for i in 1...6 {
            items.append(ArtWallpaperItem(id: "blossom-0\(i)", fileName: "blossom-0\(i).jpg", title: "Hoa đào 0\(i)", category: .dreamy, isDarkText: true))
        }
        for i in 1...4 {
            items.append(ArtWallpaperItem(id: "moonlit-0\(i)", fileName: "moonlit-0\(i).jpg", title: "Đêm trăng 0\(i)", category: .dreamy, isDarkText: false))
        }

        // Trời anime & Thiên nhiên
        for i in 1...8 {
            items.append(ArtWallpaperItem(id: "sky-0\(i)", fileName: "sky-0\(i).jpg", title: "Trời anime 0\(i)", category: .animeSky, isDarkText: i == 4 || i == 6 || i == 8))
        }
        items.append(contentsOf: [
            ArtWallpaperItem(id: "pixel-night-street", fileName: "pixel-night-street.jpg", title: "Phố đêm Pixel", category: .animeSky, isDarkText: false),
            ArtWallpaperItem(id: "pixel-sunset", fileName: "pixel-sunset.jpg", title: "Hoàng hôn Pixel", category: .animeSky, isDarkText: false),
            ArtWallpaperItem(id: "pixel-waterfall", fileName: "pixel-waterfall.jpg", title: "Thác nước Pixel", category: .animeSky, isDarkText: false),
            ArtWallpaperItem(id: "aerial-ocean", fileName: "aerial-ocean.jpg", title: "Đại dương xanh", category: .animeSky, isDarkText: false),
            ArtWallpaperItem(id: "alpine-lake", fileName: "alpine-lake.jpg", title: "Hồ núi tuyết", category: .animeSky, isDarkText: false),
            ArtWallpaperItem(id: "golden-sea", fileName: "golden-sea.jpg", title: "Biển vàng chiều muộn", category: .animeSky, isDarkText: false),
            ArtWallpaperItem(id: "misty-pines", fileName: "misty-pines.jpg", title: "Rừng thông sương mù", category: .animeSky, isDarkText: false),
        ])

        // Tranh khắc Đông Hồ (20), Thủy mặc (6), Cắt giấy (4), 12 Tháng (12)
        for i in 1...20 {
            let s = String(format: "%02d", i)
            items.append(ArtWallpaperItem(id: "dongho-\(s)", fileName: "dongho-\(s).jpg", title: "Đông Hồ \(s)", category: .woodcut, isDarkText: true))
        }
        for i in 1...6 {
            items.append(ArtWallpaperItem(id: "ink-1-0\(i)", fileName: "ink-1-0\(i).jpg", title: "Thủy mặc 0\(i)", category: .woodcut, isDarkText: true))
        }
        for i in 1...4 {
            items.append(ArtWallpaperItem(id: "papercut-0\(i)", fileName: "papercut-0\(i).jpg", title: "Cắt giấy 0\(i)", category: .woodcut, isDarkText: false))
        }
        for i in 1...12 {
            let s = String(format: "%02d", i)
            items.append(ArtWallpaperItem(id: "month-\(s)", fileName: "month-\(s).jpg", title: "Tranh Tháng \(i)", category: .woodcut, isDarkText: true))
        }

        // Phong thủy: 12 Con Giáp + 15 Ngũ Hành
        let zodiacNames = ["Tý", "Sửu", "Dần", "Mão", "Thìn", "Tỵ", "Ngọ", "Mùi", "Thân", "Dậu", "Tuất", "Hợi"]
        for i in 0..<12 {
            let s = String(format: "%02d", i)
            items.append(ArtWallpaperItem(id: "zodiac-\(s)", fileName: "zodiac-\(s).jpg", title: "Tuổi \(zodiacNames[i])", category: .fengShui, isDarkText: false))
        }
        let elMap: [(String, String)] = [("metal", "Kim"), ("wood", "Mộc"), ("water", "Thủy"), ("fire", "Hỏa"), ("earth", "Thổ")]
        for (key, viName) in elMap {
            for i in 1...3 {
                items.append(ArtWallpaperItem(id: "element-\(key)-\(i)", fileName: "element-\(key)-\(i).jpg", title: "Mệnh \(viName) \(i)", category: .fengShui, isDarkText: false))
            }
        }

        // Tài lộc: Thần Tài, Tài Lộc, Tiết Kiệm, Chữ May Mắn, Số Thiên Thần
        items.append(ArtWallpaperItem(id: "fortune-board", fileName: "fortune-board.jpg", title: "Bảng Tài Lộc", category: .fortune, isDarkText: false))
        for i in 1...10 {
            let s = String(format: "%02d", i)
            items.append(ArtWallpaperItem(id: "god-\(s)", fileName: "god-\(s).jpg", title: "Thần Tài \(s)", category: .fortune, isDarkText: false))
        }
        for i in 1...6 {
            items.append(ArtWallpaperItem(id: "wealth-\(i)", fileName: "wealth-\(i).jpg", title: "Tài lộc \(i)", category: .fortune, isDarkText: false))
            items.append(ArtWallpaperItem(id: "savings-\(i)", fileName: "savings-\(i).jpg", title: "Tiết kiệm \(i)", category: .fortune, isDarkText: true))
        }
        for i in 1...8 {
            let s = String(format: "%02d", i)
            items.append(ArtWallpaperItem(id: "charm-\(s)", fileName: "charm-\(s).jpg", title: "Chữ may mắn \(s)", category: .fortune, isDarkText: false))
            items.append(ArtWallpaperItem(id: "angel-\(s)", fileName: "angel-\(s).jpg", title: "Số thiên thần \(s)", category: .fortune, isDarkText: false))
        }

        // Thú cưng
        for i in 1...12 {
            let s = String(format: "%02d", i)
            items.append(ArtWallpaperItem(id: "pet-\(s)", fileName: "pet-\(s).jpg", title: "Bạn nhỏ \(s)", category: .pets, isDarkText: true))
        }

        return items
    }()

    static func items(for category: ArtCategory) -> [ArtWallpaperItem] {
        if category == .all { return all }
        return all.filter { $0.category == category }
    }

    static func dailyWoodcut(for date: Date = Date()) -> ArtWallpaperItem {
        let pool = items(for: .woodcut)
        let day = Calendar.current.ordinality(of: .day, in: .year, for: date) ?? 1
        return pool[day % max(1, pool.count)]
    }
}
