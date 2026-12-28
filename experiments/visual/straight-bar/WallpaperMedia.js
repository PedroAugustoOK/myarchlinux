.pragma library

function isVideo(source) {
    return /\.(mp4|m4v|mov|webm|mkv|avi)$/i.test(String(source))
}
