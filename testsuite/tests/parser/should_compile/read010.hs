-- !!! Infix record constructor.
module ShouldCompile where

import Data.Int (Int)
import Prelude (Float)

data Rec = (:<-:) { a :: Int, b :: Float }
