{-# LANGUAGE GHCForeignImportPrim #-}
{-# LANGUAGE MagicHash #-}
{-# LANGUAGE UnboxedTuples #-}
{-# LANGUAGE UnboxedSums #-}
{-# LANGUAGE UnliftedFFITypes #-}

module Main where

import Control.Monad ((>>))

import Data.List ((++))
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO, putStrLn)

import GHC.Exts
import GHC.Word

foreign import prim "sumWord"
  sumWord# :: Word# -> (# (# #) | Word# #)

render :: Word# -> String
render w# =
  case sumWord# w# of
    (# (# #) | #) -> "none"
    (# | r# #) -> "some " ++ show (W# r#)

main :: IO ()
main = do
  putStrLn (render 0##)
  putStrLn (render 5##)
