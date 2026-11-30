-- Using overloaded labels as strings, slightly pointlessly

{-# LANGUAGE OverloadedLabels
           , TypeFamilies
  #-}

import Control.Monad ((>>))
import Data.List ((++))
import Data.Char (Char)
import Data.Function (($))
import System.IO (print, putStrLn)
import Prelude (type (~))
import GHC.OverloadedLabels
import Data.Proxy ( Proxy(..) )
import GHC.TypeLits ( KnownSymbol, symbolVal )

instance (KnownSymbol x, c ~ Char) => IsLabel x [c] where
  fromLabel = symbolVal (Proxy :: Proxy x)

main = do putStrLn #x
          print $ #x ++ #y
