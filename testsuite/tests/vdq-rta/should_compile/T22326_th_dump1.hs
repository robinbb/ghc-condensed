{-# LANGUAGE RequiredTypeArguments #-}
{-# LANGUAGE TemplateHaskell #-}

module T22326_th_dump1 where

import Prelude (Double, Integer, Num(fromInteger))

$([d| f :: Integer -> forall a -> Num a => a
      f n (type t) = fromInteger n :: t
    |])

$([d| x = 42 `f` (type Double)
      n = f 42 (type Integer)
    |])