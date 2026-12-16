#!/usr/bin/env ruby
# frozen_string_literal: true
# GHC.CmmToAsm.X86.CodeGen without its -fmax-pmcheck-models pragma: the
# dyadic-MachOp equation of getRegister' becomes a call to a top-level
# getRegisterDyadic that holds its body and where verbatim (the vector
# helpers in that where inherited the models the forty earlier
# nested-pattern equations had left), and the four 16-element list-literal
# pattern guards of vector_shuffle_int8x16 become equality guards (the
# checker expands a list literal per element). Exact edits; aborts on a
# miss.
ROOT = '/home/anon/repos/robinbb/ghc-condensed'
Dir.chdir(ROOT)
path = 'compiler/GHC/CmmToAsm/X86/CodeGen.hs'
src = File.read(path)
pragma = src[/^-- The pattern-match checker needs about 200000 models.*?\{-# OPTIONS_GHC -fmax-pmcheck-models=200000 #-\}\n/m] or abort 'no pragma block'
src = src.sub(pragma, '')
abort 'pragma still there' if src.include?('fmax-pmcheck-models')
n = src.scan(/^\s*\| \[[0-9, ]+\] <- is ->/).size
abort "#{n} list-literal guards, expected 4" unless n == 4
src = src.gsub(/^(\s*\| )(\[[0-9, ]+\]) <- is( ->)/) { "#{Regexp.last_match(1)}is == #{Regexp.last_match(2)}#{Regexp.last_match(3)}" }
lines = src.lines
h = lines.index("getRegister' platform is32Bit (CmmMachOp mop [x, y]) = do -- dyadic MachOps\n") or abort 'no dyadic head'
t = lines.index { |l| l.start_with?("getRegister' platform _is32Bit (CmmMachOp mop [x, y, z]) = do") } or abort 'no ternary head'
e = lines.index { |l| l.start_with?('intLoadCode ::') } or abort 'no intLoadCode'
body = lines[(h + 1)...t]
abort 'body does not end with a blank line' unless body.last == "\n"
call = "getRegister' platform is32Bit (CmmMachOp mop [x, y]) = getRegisterDyadic platform is32Bit mop x y\n\n"
newfn = ["-- The dyadic MachOps, a function of their own and not an equation of\n",
         "-- getRegister': the helpers in its where inherited the models the forty\n",
         "-- equations before it had left, far over -fmax-pmcheck-models (an error\n",
         "-- in this compiler); at the top level they start from one.\n",
         "getRegisterDyadic :: HasDebugCallStack => Platform -> Bool -> MachOp -> CmmExpr -> CmmExpr -> NatM Register\n",
         "getRegisterDyadic platform is32Bit mop x y = do -- dyadic MachOps\n"] + body
File.write(path, (lines[0...h] + [call] + lines[t...e] + newfn + lines[e..]).join)
puts "edited #{path}: pragma removed, 4 guards, body of #{body.size} lines moved"
# the vector_shuffle_int8x16 comment on the guards
src = File.read(path)
old = "          -- PUNPCKLBW / PUNPCKHBW\n          | is == [0,16,1,17"
abort 'no PUNPCKLBW comment' unless src.scan(old).size == 1
File.write(path, src.sub(old) { "          -- PUNPCKLBW / PUNPCKHBW (the masks compared, not matched: the\n          -- pattern-match checker expands a list literal per element)\n          | is == [0,16,1,17" })
puts 'commented the guards'
