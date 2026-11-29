{-# LANGUAGE TypeFamilies, TypeOperators #-}
module T7939 where
import Data.Maybe (Maybe(Just, Nothing))
import Data.Bool (Bool(False, True))
import Data.Int (Int)
import System.IO (IO)
import Data.Kind (Type)

class Foo a where
   type Bar a b

type family F a
type instance F Int = Bool

type family G a where
  G Int = Bool

type family H a where
  H False = True

type family J a where
  J '[] = False
  J (h ': t) = True

type family K a where
  K '[] = Nothing
  K (h ': t) = Just h

type L :: k -> Type -> k
type family L a b where
  L Int Int = Bool
  L Maybe Bool = IO
