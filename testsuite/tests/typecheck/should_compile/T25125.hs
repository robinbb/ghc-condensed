module T25125 where

import Data.String (String)
import Prelude (undefined)

import GHC.TypeNats

newtype NonEmptyText (n :: Nat) = NonEmptyText String

toT :: NonEmptyText 10 -> String
toT = undefined

fromT :: forall n. String -> NonEmptyText n
fromT t = undefined

baz = ()
  where
    _validate :: forall n. (1 <= n) => NonEmptyText 10 -> (NonEmptyText n)
    _validate n = fromT (toT (_check n))


    -- Giving a type signature works
    --check :: forall n. (1 <= n) => NonEmptyText n -> AppM (NonEmptyText n)
    _check = _check2
    -- Eta expanding check works
    --check x = check2 x

    _check2 :: forall n. (1 <= n) => NonEmptyText n -> (NonEmptyText n)
    _check2 inputText = undefined
