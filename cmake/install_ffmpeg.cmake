# FFmpeg 依赖: 用 BtbN latest tag(asset 名固定), 避免固定 autobuild 旧包被清理后 404。
# 历史事故: 固定 autobuild-2026-10-16 包在 BtbN 清理旧构建后返回 404, CI 下载失败;
# latest 每次取当前最新构建, 重建窗口由下方3次重试兜底。
# 现加 STATUS 检查 + 最多3次重试 + 失败 FATAL_ERROR 明确报错。
set(FFMPEG_URL "https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-master-latest-win64-gpl-shared.zip")
set(FFMPEG_ARCHIVE "${CMAKE_BINARY_DIR}/ffmpeg.zip")
set(FFMPEG_DIR "${CMAKE_BINARY_DIR}/ffmpeg-master-latest-win64-gpl-shared")

if(NOT EXISTS ${FFMPEG_DIR})
	message(STATUS "Downloading FFmpeg... ${FFMPEG_URL}")
	set(download_ok FALSE)
	foreach(attempt RANGE 1 3)
		file(DOWNLOAD ${FFMPEG_URL} ${FFMPEG_ARCHIVE} SHOW_PROGRESS STATUS dl_status TIMEOUT 600)
		list(GET dl_status 0 dl_code)
		if(dl_code EQUAL 0 AND EXISTS ${FFMPEG_ARCHIVE})
			set(download_ok TRUE)
			break()
		endif()
		message(WARNING "FFmpeg 下载失败(第${attempt}次): ${dl_status}, 稍后重试...")
		file(REMOVE ${FFMPEG_ARCHIVE})
	endforeach()
	if(NOT download_ok)
		message(FATAL_ERROR "FFmpeg 下载失败: ${FFMPEG_URL} (${dl_status})")
	endif()
	file(ARCHIVE_EXTRACT INPUT ${FFMPEG_ARCHIVE} DESTINATION "${CMAKE_BINARY_DIR}")
endif()

set(FFMPEG_LIBS
	avcodec
	avdevice
	avfilter
	avformat
	avutil
	swscale
	swresample
)

set(FFMPEG_BIN_DIR ${FFMPEG_DIR}/bin)
set(FFMPEG_LIB_DIR ${FFMPEG_DIR}/lib)
set(FFMPEG_INCLUDE_DIR ${FFMPEG_DIR}/include)

link_directories(${FFMPEG_LIB_DIR})
include_directories(${FFMPEG_INCLUDE_DIR})
