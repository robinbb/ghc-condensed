{-# LANGUAGE TypeFamilies #-}
module T26176 where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Prelude (undefined)

-- In a previous version of GHC this test led to
-- a very misleading error message

import GHC.TypeNats

data T = X
type family FA t where FA X = 1
type family FB t where FB X = 2

foo :: forall p (t :: T). p t
foo = undefined
 where
  _a :: SNat 5
  _a = _b

  _b :: SNat (FA t)
  _b = undefined

  _c :: SNat 3
  _c = _d

  _d :: SNat (FB t)
  _d = undefined

  _x = bar @t

bar :: FA t <= FB t => p t
bar = undefined
