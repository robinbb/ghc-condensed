{-# LANGUAGE TemplateHaskell #-}
module T23944A where

import Control.Applicative (Applicative(pure))

import Language.Haskell.TH

foo :: DecsQ
foo = pure []
