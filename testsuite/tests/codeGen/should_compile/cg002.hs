
module M where
import Data.List (map)
import Data.Function ((.))
import Data.Char
{-# INLINE f #-}
f = map ord . map chr
