{-# LANGUAGE TemplateHaskell #-}
module Citeproc.Data
  (localeFiles)
where
import Prelude (fromInteger)
import System.IO (FilePath)
import Data.ByteString (ByteString)
import Data.FileEmbed

localeFiles :: [(FilePath, ByteString)]
localeFiles = $(embedDir "locales")

