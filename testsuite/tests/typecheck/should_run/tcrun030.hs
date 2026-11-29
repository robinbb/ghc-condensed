{-# LANGUAGE UndecidableInstances #-}

-- Test recursive dictionaries

module Main where

import Data.Bool (Bool(False, True))
import Data.Eq (Eq((==)))
import System.IO (print)

data D r = ZeroD | SuccD (r (D r));

instance (Eq (r (D r))) => Eq (D r) where
    ZeroD     == ZeroD     = True
    (SuccD a) == (SuccD b) = a == b
    _         == _         = False;

equalDC :: D [] -> D [] -> Bool;
equalDC = (==);

foo :: D []
foo = SuccD [SuccD [ZeroD], ZeroD]

main = print (foo == foo)
