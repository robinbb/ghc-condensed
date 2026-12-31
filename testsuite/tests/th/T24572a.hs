{-# LANGUAGE TemplateHaskell, RequiredTypeArguments #-}

module T24572a where

import Prelude

idee :: forall a -> a -> a
idee _ x = x

f = $([| idee (forall a. a ~ Int => a -> a) |])

type (!@#) = Bool

g :: Bool -> Bool
g = $([| idee (!@#) |])
