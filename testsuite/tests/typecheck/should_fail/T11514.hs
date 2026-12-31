
module T11514 where

import Prelude

foo :: forall a. (Show a => a -> a) -> ()
foo = undefined
