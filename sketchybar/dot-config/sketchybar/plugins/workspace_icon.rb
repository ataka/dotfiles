#!/usr/bin/env ruby
# frozen_string_literal: true

require 'shellwords'

# SketchyBar から起動されると LANG が無く US-ASCII 扱いになり、
# 日本語のアプリ名 (例: システム情報) で shellescape が例外を出すので UTF-8 に固定する
Encoding.default_external = Encoding::UTF_8

config_dir = ARGV[0]
workspace_id = ARGV[1]
apps = `aerospace list-windows --workspace #{workspace_id} --format '%{app-name}'`
icon_map = "#{config_dir}/plugins/icon_map.sh"

icons = apps.each_line
            .uniq
            .map { |app| `#{icon_map} #{app.chomp.shellescape}` }
            .map(&:strip) # icon_map.sh (v3) は末尾に空白と改行を付けて返す

if icons.empty?
  puts '--'
else
  puts icons.join
end
