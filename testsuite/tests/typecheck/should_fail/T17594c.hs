{-# LANGUAGE TypeAbstractions #-}
module T17594c where

import Prelude  -- prelude-imports: no dump; list the names by hand

id' :: forall a. [a]
id' = [\ @t -> undefined :: t]
