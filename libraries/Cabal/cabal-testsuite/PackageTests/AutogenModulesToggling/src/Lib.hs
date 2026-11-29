module Lib (bar) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Generated (foo)

bar :: String
bar = "The module says: " ++ foo
