-- !!! Infix record constructor.
module ShouldCompile where

import Prelude

data Rec = (:<-:) { a :: Int, b :: Float }
