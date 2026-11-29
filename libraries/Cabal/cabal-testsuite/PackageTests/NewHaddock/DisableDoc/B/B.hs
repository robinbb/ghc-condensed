-- | Module using external dependency and mentioning it in haddocks
module B (b) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import A

-- | Use 'a'
b :: Int
b = a
