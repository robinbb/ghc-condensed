
module M where

import Control.Monad ((>>))

import System.IO (IO)
import Prelude (undefined)

-- The array package used to have things in this sort of pattern, where
-- the "parse error" rule is needed to close the do block's layout

f :: [IO ()]
f = [do
   undefined
   undefined
   | _ <- undefined]

