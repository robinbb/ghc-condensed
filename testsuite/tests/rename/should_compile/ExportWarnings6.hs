-- T is exported with a warning and again, unwarned, through the module
-- re-export of this module itself: the one duplicate export of a name
-- that is not an error, so the incomplete export warning still fires
module ExportWarnings6 ({-# WARNING "warn" #-} T(..), module ExportWarnings6) where
data T = MkT
