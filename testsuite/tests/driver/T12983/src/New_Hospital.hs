module Hospital where

import Prelude  -- prelude-imports: no dump; list the names by hand

import ShortText

foo :: Int -> String
foo i = toString (ShortText (show i))
