{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE TypeFamilies #-}

module T68Spec (main, spec) where

import Data.Maybe (Maybe)
import Control.Monad (Monad(return))
import System.IO (IO)

import Data.Kind (Type)
import Generics.Deriving.TH
import Test.Hspec

main :: IO ()
main = hspec spec

spec :: Spec
spec = return ()

type family F68 :: Type -> Type
type instance F68 = Maybe
data T68 a = MkT68 (F68 a)
$(deriveAll1 ''T68)
