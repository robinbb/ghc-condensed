{-# LANGUAGE TypeFamilies, TemplateHaskell #-}

module T7477 where

import Control.Monad ((>>), (>>=))

import Data.Bool (Bool)
import Control.Monad (Monad(return))
import Data.Int (Int)

import Language.Haskell.TH

type family F (a :: k)
type instance F Int = Bool

$( do { info <- reifyInstances ''F [ConT ''Int]
      ; reportWarning (pprint info)
      ; return [] })
