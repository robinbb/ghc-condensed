{-# LANGUAGE CPP, QuasiQuotes #-}

module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import T4150A

myHtmlsTemplate = [multiLineStr|
#include "T4150template.txt"
|]

somethingElse :: NoSuchType
somethingElse = undefined

main :: IO ()
main = print myHtmlsTemplate

