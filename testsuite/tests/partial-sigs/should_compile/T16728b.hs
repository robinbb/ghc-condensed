{-# LANGUAGE PartialTypeSignatures #-}
module Bug where

import Prelude

g,h:: forall a. a -> _

g x = x       -- Instantiates the wildcard to 'a'

h _ = True    -- Instantiates the wildcard to Bool

