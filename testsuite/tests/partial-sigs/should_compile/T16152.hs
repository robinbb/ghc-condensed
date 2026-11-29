{-# Language PartialTypeSignatures #-}

module T16152 where

import Prelude (undefined)

top :: forall f. _
top = undefined
