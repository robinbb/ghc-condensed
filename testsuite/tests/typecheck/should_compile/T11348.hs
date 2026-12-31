
module T11348 where

import Prelude

import Data.Kind
import Data.Proxy

type family TrivialFamily t :: Type
type instance TrivialFamily (_ :: Type) = Bool

data R where
    R :: Proxy Bool -> R

type ProblemType t = 'R ('Proxy :: Proxy (TrivialFamily t))
