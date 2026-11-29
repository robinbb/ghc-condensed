{-# LANGUAGE TemplateHaskell #-}
module T14204 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import GHC.StaticPtr
import Language.Haskell.TH

main :: IO ()
main = putStrLn (deRefStaticPtr $(pure (StaticE (LitE (StringL "wat")))))
