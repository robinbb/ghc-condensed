{-# LANGUAGE TemplateHaskell #-}

module T17551 where

import Prelude

import Language.Haskell.TH

data Foo = Foo { foo :: Int }
data Bar = Bar { foo :: Int }

$(do
    TyConI (DataD _ _ _ _ [RecC _ [(field, _, _)]] _) <- reify ''Bar
    _ <- reify field
    pure []
  )
