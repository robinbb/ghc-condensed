
module PushHRIf where

import Data.Bool (Bool(True))
import Data.Function (id)

foo = (if True then id else id) :: forall a. a -> a

bar = (foo 'x', foo True)
