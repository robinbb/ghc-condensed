{-# LANGUAGE CPP #-}

module Distribution.Client.Compat.Directory
  ( setModificationTime
  , createFileLink
  , pathIsSymbolicLink
  , getSymbolicLinkTarget
  ) where


import System.Directory (setModificationTime)

import System.Directory (createFileLink, getSymbolicLinkTarget, pathIsSymbolicLink)

-------------------------------------------------------------------------------
-- setModificationTime
-------------------------------------------------------------------------------


-------------------------------------------------------------------------------
-- Symlink
-------------------------------------------------------------------------------

