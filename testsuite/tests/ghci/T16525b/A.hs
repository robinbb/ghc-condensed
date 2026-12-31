module A (a) where

import Prelude

import B

a :: () -> IO Int
a x = b x
