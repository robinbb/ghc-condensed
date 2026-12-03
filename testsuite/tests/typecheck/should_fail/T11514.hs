
module T11514 where

import Text.Show (Show)
import Prelude (undefined)

foo :: forall a. (Show a => a -> a) -> ()
foo = undefined
