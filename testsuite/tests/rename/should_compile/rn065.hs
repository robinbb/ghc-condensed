
{-# LANGUAGE RecordWildCards #-}

-- trac #1491

module Foo where

import Prelude (fromInteger)

import Prelude (Num((+)))

import Rn065A

f T{..} = a + 1
