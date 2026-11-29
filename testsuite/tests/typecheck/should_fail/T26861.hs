{-# LANGUAGE NegativeLiterals #-}
{-# LANGUAGE RequiredTypeArguments #-}

module T26861 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Data.Proxy
import GHC.TypeLits

main :: IO ()
main = print (natVis (-42))

natVis :: forall a -> KnownNat a => Integer
natVis n = natVal (Proxy @n)
