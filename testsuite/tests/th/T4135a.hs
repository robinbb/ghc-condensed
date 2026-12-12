{-# LANGUAGE TemplateHaskell, TypeFamilies #-}

module T4135a where

import Data.String (String)

import Control.Monad
import Language.Haskell.TH
import qualified Data.List.NonEmpty as NE
import Prelude (maybe, error, (.))

class Foo a where
    type FooType a

createInstance' :: Q Type -> Q Dec
createInstance' t = liftM (maybe (error "head: empty list") NE.head . NE.nonEmpty) [d|
    instance Foo $t where
      type FooType $t = String |]
