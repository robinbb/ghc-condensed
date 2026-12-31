{-# OPTIONS_GHC -fplugin-opt Simple.SourcePlugin:a #-}
{-# LANGUAGE TemplateHaskell, QuasiQuotes #-}
module B where

import Prelude

import QuasiQuotation

$(return [])

x = [stringify|x|]
