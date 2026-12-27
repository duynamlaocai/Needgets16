import SwiftUI
import UIKit

enum ArtCategory: String, CaseIterable, Identifiable {
    case all = "Tất cả"
    case vietnam = "Việt Nam"
    case dreamy = "Mơ màng"
    case animeSky = "Trời anime"
    case woodcut = "Tranh khắc"

    var id: String { rawValue }
}

private final class ArtImageCache {
    static let shared = ArtImageCache()
    let thumbs = NSCache<NSString, UIImage>()
    let full = NSCache<NSString, UIImage>()

    private init() {
        thumbs.countLimit = 80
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
    static let all: [ArtWallpaperItem] = [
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
        ArtWallpaperItem(id: "blossom-01", fileName: "blossom-01.jpg", title: "Hoa đào sương mai", category: .dreamy, isDarkText: true),
        ArtWallpaperItem(id: "blossom-02", fileName: "blossom-02.jpg", title: "Cánh hoa rơi", category: .dreamy, isDarkText: true),
        ArtWallpaperItem(id: "blossom-03", fileName: "blossom-03.jpg", title: "Vườn xuân dịu êm", category: .dreamy, isDarkText: true),
        ArtWallpaperItem(id: "blossom-04", fileName: "blossom-04.jpg", title: "Sắc hồng mơ màng", category: .dreamy, isDarkText: true),
        ArtWallpaperItem(id: "blossom-05", fileName: "blossom-05.jpg", title: "Nắng nhẹ hiên nhà", category: .dreamy, isDarkText: true),
        ArtWallpaperItem(id: "blossom-06", fileName: "blossom-06.jpg", title: "Cành xuân", category: .dreamy, isDarkText: true),
        ArtWallpaperItem(id: "moonlit-01", fileName: "moonlit-01.jpg", title: "Ánh trăng đêm thanh", category: .dreamy, isDarkText: false),
        ArtWallpaperItem(id: "moonlit-02", fileName: "moonlit-02.jpg", title: "Đêm trăng rằm", category: .dreamy, isDarkText: false),
        ArtWallpaperItem(id: "moonlit-03", fileName: "moonlit-03.jpg", title: "Bầu trời tĩnh lặng", category: .dreamy, isDarkText: false),
        ArtWallpaperItem(id: "moonlit-04", fileName: "moonlit-04.jpg", title: "Trăng trên mặt hồ", category: .dreamy, isDarkText: false),
        ArtWallpaperItem(id: "comet-dusk", fileName: "comet-dusk.jpg", title: "Sao chổi hoàng hôn", category: .dreamy, isDarkText: false),
        ArtWallpaperItem(id: "dark-moon", fileName: "dark-moon.jpg", title: "Trăng khuya tối giản", category: .dreamy, isDarkText: false),

        // Trời anime & Thiên nhiên
        ArtWallpaperItem(id: "sky-01", fileName: "sky-01.jpg", title: "Mây xanh mùa hạ", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "sky-02", fileName: "sky-02.jpg", title: "Chiều tà rực rỡ", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "sky-03", fileName: "sky-03.jpg", title: "Chân trời tím biếc", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "sky-04", fileName: "sky-04.jpg", title: "Bình minh trong trẻo", category: .animeSky, isDarkText: true),
        ArtWallpaperItem(id: "sky-05", fileName: "sky-05.jpg", title: "Hoàng hôn kẹo ngọt", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "sky-06", fileName: "sky-06.jpg", title: "Mây trắng nắng vàng", category: .animeSky, isDarkText: true),
        ArtWallpaperItem(id: "sky-07", fileName: "sky-07.jpg", title: "Đêm sao lấp lánh", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "sky-08", fileName: "sky-08.jpg", title: "Trời thu dịu nhẹ", category: .animeSky, isDarkText: true),
        ArtWallpaperItem(id: "pixel-night-street", fileName: "pixel-night-street.jpg", title: "Phố đêm Pixel", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "pixel-sunset", fileName: "pixel-sunset.jpg", title: "Hoàng hôn Pixel", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "pixel-waterfall", fileName: "pixel-waterfall.jpg", title: "Thác nước Pixel", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "aerial-ocean", fileName: "aerial-ocean.jpg", title: "Đại dương xanh", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "alpine-lake", fileName: "alpine-lake.jpg", title: "Hồ núi tuyết", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "golden-sea", fileName: "golden-sea.jpg", title: "Biển vàng chiều muộn", category: .animeSky, isDarkText: false),
        ArtWallpaperItem(id: "misty-pines", fileName: "misty-pines.jpg", title: "Rừng thông sương mù", category: .animeSky, isDarkText: false),

        // Tranh khắc & Đông Hồ & Thủy mặc
        ArtWallpaperItem(id: "dongho-01", fileName: "dongho-01.jpg", title: "Tranh Đông Hồ 01", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "dongho-02", fileName: "dongho-02.jpg", title: "Tranh Đông Hồ 02", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "dongho-03", fileName: "dongho-03.jpg", title: "Tranh Đông Hồ 03", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "dongho-04", fileName: "dongho-04.jpg", title: "Tranh Đông Hồ 04", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "dongho-05", fileName: "dongho-05.jpg", title: "Tranh Đông Hồ 05", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "dongho-06", fileName: "dongho-06.jpg", title: "Tranh Đông Hồ 06", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "dongho-07", fileName: "dongho-07.jpg", title: "Tranh Đông Hồ 07", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "dongho-08", fileName: "dongho-08.jpg", title: "Tranh Đông Hồ 08", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "dongho-09", fileName: "dongho-09.jpg", title: "Tranh Đông Hồ 09", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "dongho-10", fileName: "dongho-10.jpg", title: "Tranh Đông Hồ 10", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "ink-1-01", fileName: "ink-1-01.jpg", title: "Thủy mặc sơn thủy 01", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "ink-1-02", fileName: "ink-1-02.jpg", title: "Thủy mặc sơn thủy 02", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "ink-1-03", fileName: "ink-1-03.jpg", title: "Thủy mặc sơn thủy 03", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "ink-1-04", fileName: "ink-1-04.jpg", title: "Thủy mặc sơn thủy 04", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "ink-1-05", fileName: "ink-1-05.jpg", title: "Thủy mặc sơn thủy 05", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "ink-1-06", fileName: "ink-1-06.jpg", title: "Thủy mặc sơn thủy 06", category: .woodcut, isDarkText: true),
        ArtWallpaperItem(id: "papercut-01", fileName: "papercut-01.jpg", title: "Tranh cắt giấy 01", category: .woodcut, isDarkText: false),
        ArtWallpaperItem(id: "papercut-02", fileName: "papercut-02.jpg", title: "Tranh cắt giấy 02", category: .woodcut, isDarkText: false),
        ArtWallpaperItem(id: "papercut-03", fileName: "papercut-03.jpg", title: "Tranh cắt giấy 03", category: .woodcut, isDarkText: false),
        ArtWallpaperItem(id: "papercut-04", fileName: "papercut-04.jpg", title: "Tranh cắt giấy 04", category: .woodcut, isDarkText: false)
    ]

    static func items(for category: ArtCategory) -> [ArtWallpaperItem] {
        if category == .all { return all }
        return all.filter { $0.category == category }
    }
}
