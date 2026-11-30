-- Test that UTF-8 is passed through correctly by hsc2hs

#define uni Ⴀ

#let name = "αβγ"

import Prelude (fromInteger)
import System.IO (print)
main = let (#name) = 3 in print (#name)
