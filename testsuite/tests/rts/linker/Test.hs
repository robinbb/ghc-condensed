module Test where

import Prelude  -- prelude-imports: no dump; list the names by hand
import qualified Data.List.NonEmpty as NE

f :: Int -> Int
f x = x + maybe (error "head: empty list") NE.head (NE.nonEmpty caf)

-- make sure that even when we have a CAF, we can unload the code
caf :: [Int]
caf = [1..10]

foreign export ccall f :: Int -> Int

