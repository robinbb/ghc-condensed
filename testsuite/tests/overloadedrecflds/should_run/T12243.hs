{-# LANGUAGE AllowAmbiguousTypes
           , OverloadedLabels
  #-}

import Prelude  -- prelude-imports: no dump; list the names by hand
import GHC.TypeLits (Symbol, KnownSymbol, symbolVal)
import Data.Proxy

foo = #foo
  where
    fromLabel :: forall (x :: Symbol) . KnownSymbol x => ()
    fromLabel = ()

bar = #bar
  where
    fromLabel :: forall (x :: Symbol) . KnownSymbol x => String
    fromLabel = symbolVal (Proxy :: Proxy x)

main = do print foo
          print bar
