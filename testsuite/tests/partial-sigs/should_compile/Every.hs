{-# LANGUAGE PartialTypeSignatures #-}
module Every where

import Prelude

every :: _ -> _ -> Bool
every _ [] = True
every p (x:xs) = p x && every p xs
