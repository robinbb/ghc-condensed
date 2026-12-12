{-# LANGUAGE TemplateHaskell #-}

module T17551 where

import Control.Monad (fail, (>>=), (>>))

import Control.Applicative (Applicative(pure))
import Data.Int (Int)

import Language.Haskell.TH

data Foo = Foo { foo :: Int }
data Bar = Bar { foo :: Int }

$(do
    TyConI (DataD _ _ _ _ [RecC _ [(field, _, _)]] _) <- reify ''Bar
    reify field
    pure []
  )
