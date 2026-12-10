require('tests.setup')

local h = require('helpers')
local cfg_mgr = require('config.config')
local test_eutils = require('tests.test_encoder_utils')
local test_mpv_encoder = require('tests.test_mpv_encoder')
local test_ffmpeg_encoder = require('tests.test_ffmpeg_encoder')
local encoder = require('encoder.encoder')

print("Running helpers tests...")
h.run_tests()
print("helpers tests passed.")

print("Running config tests...")
cfg_mgr.run_tests()
print("config tests passed.")

print("Running encoder utility tests...")
test_eutils.run_tests()
print("encoder utility tests passed.")

print("Running mpv encoder tests...")
test_mpv_encoder.run_tests()
print("mpv encoder tests passed.")

print("Running ffmpeg encoder tests...")
test_ffmpeg_encoder.run_tests()
print("ffmpeg encoder tests passed.")

print("Running encoder facade tests...")
encoder.run_tests()
print("encoder facade tests passed.")

print("ALL TESTS PASSED")
