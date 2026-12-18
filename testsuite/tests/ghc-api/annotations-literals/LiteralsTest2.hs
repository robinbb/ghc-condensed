{-# LANGUAGE MagicHash #-}
module LiteralsTest2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

x,y :: Int
x = 0003
y = 0x04

s :: String
s = "\x20"

c :: Char
c = '\x20'

d :: Double
d = 0.00

blah = x'
  where
    _charH = '\x41'#
    _intH = 0004#
    _wordH = 005##
    _floatH = 3.20#
    _doubleH = 04.16##
    x' = 1
