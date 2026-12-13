{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeApplications #-}
module T15437A where

import Data.Eq ((==))
import Data.Proxy (Proxy(Proxy))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Int (Int)

import Language.Haskell.TH.Syntax (Q, TExp)

get :: forall a. Proxy a -> Int
get _ = 1

foo :: forall a. Proxy a -> Q (TExp Int)
foo _ = [|| get @a Proxy ||]
