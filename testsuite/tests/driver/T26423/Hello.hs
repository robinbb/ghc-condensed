module Hello (hello) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test

hello :: String
hello = "Imported from dependency 'test':" <> show test
