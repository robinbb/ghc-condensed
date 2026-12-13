{-# LANGUAGE RecordWildCards #-}

module ImportNullaryRecordWildcard where

import ImportNullaryRecordWildcardA as A
import ImportNullaryRecordWildcardB as B

g A.X {..} = ()

h B.X {..} = ()
