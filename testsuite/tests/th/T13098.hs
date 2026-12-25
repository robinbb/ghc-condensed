{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE ViewPatterns #-}

module T13098 where

import Prelude (fromInteger)

import Data.Bool (Bool(True))
import Data.Maybe (Maybe(Nothing))
import Control.Monad (sequence)
import Data.Int (Int)

import Language.Haskell.TH

$( sequence [ dataD (cxt []) (mkName "T") [PlainTV (mkName "a") BndrReq]
                     Nothing [normalC (mkName "T") []] [] ] )

-- Opaque, a view that can fail, so that the spliced pragma is not decided
pattern U :: T a
pattern U <- ((\T -> True) -> True)

$( sequence [ pragCompleteD [mkName "U"] Nothing ] )

$([d| class LL f where
        go :: f a -> ()

      instance LL [] where
        go _ = ()

      pattern T2 :: LL f => f a
      pattern T2 <- (go -> ())

      {-# COMPLETE T2 :: [] #-}

      -- No warning
      foo :: [a] -> Int
      foo T2 = 5
    |])
