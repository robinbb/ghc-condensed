module MyLib (someFunc) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Control.Concurrent.Async

someFunc :: IO (Async ())
someFunc = async (return ())
