// DexiTreeDraw.pas is part of
//
// DEXiWin, DEXi Decision Modeling Software
//
// Copyright (C) 2023-2026 Department of Knowledge Technologies, Jožef Stefan Institute
//
// DEXiWin is free software, distributed under terms of the GNU General Public License
// as published by the Free Software Foundation, either version 3 of the License,
// or (at your option) any later version.
//
// ----------
// DexiTreeDraw.pas implements the top-level DEXiWin tree drawing algorithm that connects
// WinTreeDraw.pas with actual DEXi models, DEXiWin format settings and users' selection
// of nodes to display.
// DexiTreeDraw.pas also implements saving and loading of TreeView settings
// (DexiTreeDrawingAlgorithm) to/from the <TREEVIEW> element of a .dxi file.
//
// DAG extension (2026): when DrawDAG is set, MakeNodes creates a single drawing node for each
// visible attribute, connected by the tree (parents) and secondary edges (other outputs).
// The DAG is derived from DEXi links: a linked attribute (IsLinked) is "glued" with the attribute
// it is linked to (following Link), so that both are represented by a single node. That node keeps
// its parent from the Link's tree position; the parent of the linked attribute becomes a secondary
// output. The DAG structure is presented to MakeDagNodes through the virtual hooks
// AttributeInputs, AttributeOutputs and AttributeParent, which work on representatives only.
// After changing DrawDAG, call Restructure (or MakeNodes) to rebuild the nodes.
//
// TreeView settings (2026): ZoomMode and Zoom hold the view's zoom so that it can be saved
// with the model; Reset restores all defaults. Saving/loading is in DexiTreeDrawXml.pas.
//
// Principles of saving TreeView settings:
// - Only non-default values are written. Drawing settings are compared with a freshly
//   created DexiTreeDrawingAlgorithm. Class formats are written as differences from their
//   parent format ('all' is compared with 'all' of the fresh drawing) and are loaded in the
//   order of the format hierarchy, parent first, so that the propagating setters of
//   TreeNodeFormat reproduce the saved state.
// - Only platform-independent values are written: pens, brushes, fonts, colors and borders
//   use the AsString forms of PenInfo, BrushInfo, FontInfo, ColorInfo and ImgBorder.
// - Attributes are referenced by Att.ParentIndices (Utils.IntArrayToStr) and found with
//   DexiModel.AttributeByIndices; the model structure must be loaded before Load is called.
// ----------

namespace DexiWin;

interface

 uses
  System.Drawing,
  System.Drawing.Drawing2D,
  System.Windows.Forms,
  RemObjects.Elements.RTL,
  DexiUtils,
  DexiLibrary;

type
  DexiTreeDrawingAlgorithm = public class (WinTreeDrawingAlgorithm)
  private
    fModel: weak DexiModel;
    fFormats: TreeNodeFormat;
    fPrunedAttributes := new List<DexiAttribute>;
    fSelectedAttributes := new List<DexiAttribute>;
    fAssignedFormats := new Dictionary<DexiAttribute, TreeNodeFormat>;
    fLinkedFrom := new Dictionary<DexiAttribute, List<DexiAttribute>>; // representative -> linked attributes glued to it
  protected
    method MakeFormats;
    method SetDefaults;
    method MakeTreeNodes;
    method PrepareLinks;
    method MakeDagNodes;
  public
    method Representative(aAttribute: DexiAttribute): DexiAttribute;
    method AttributeInputs(aAttribute: DexiAttribute): List<DexiAttribute>; virtual;
    method AttributeOutputs(aAttribute: DexiAttribute): List<DexiAttribute>; virtual;
    method AttributeParent(aAttribute: DexiAttribute): DexiAttribute; virtual;
    method DefaultClass(aAttribute: DexiAttribute): String;
    method AssignedClass(aAttribute: DexiAttribute): String;
    method DefaultFormat(aAttribute: DexiAttribute): TreeNodeFormat;
    method AssignedFormat(aAttribute: DexiAttribute): TreeNodeFormat;
    method CommonFormat(aAttributes: List<DexiAttribute>): TreeNodeFormat;
    constructor (aModel: DexiModel);
    method Reset;
    method Cleanup;
    method MakeNodes;
    method Restructure;
    property Model: DexiModel read fModel;
    property ZoomMode: PreviewZoomMode;
    property Zoom: Float;
    property Formats: TreeNodeFormat read fFormats;
    property SelectedAttributes: List<DexiAttribute> read fSelectedAttributes;
    property PrunedAttributes: List<DexiAttribute> read fPrunedAttributes;
    property AssignedFormats: Dictionary<DexiAttribute, TreeNodeFormat> read fAssignedFormats;
  end;

type
  DexiTreeDrawNode = public class (WinTreeDrawNode)
  private
    fAttribute: DexiAttribute;
  protected
    method GetDexiDrawingAlgorithm: DexiTreeDrawingAlgorithm;
    method GetNodeClass: String; override;
    method SetNodeClass(aClass: String); override;
    method GetNodeFormat: TreeNodeFormat; override;
    method SetNodeFormat(aFormat: TreeNodeFormat); override;
    method GetIsSelected: Boolean; override;
  public
    constructor (aAttribute: DexiAttribute);
    property DrawingAlgorithm: DexiTreeDrawingAlgorithm read GetDexiDrawingAlgorithm; reintroduce;
    property Attribute: DexiAttribute read fAttribute write fAttribute;
  end;

type
  DexiTreeDrawXml = public static class
  private
    class const OrientationNames = ['TopDown', 'LeftRight', 'BottomUp', 'RightLeft'];
    class const DrawMethodNames = ['BottomUp', 'Walker', 'QP'];
    class const AlignParentsNames = ['Descendants', 'Subtree'];
    class const ConnectorNames = ['Center', 'Spread'];
    class const ShapeNames = ['Rectangle', 'RoundRect', 'Ellipse'];
    class const AlignNames = ['Left', 'Center', 'Right'];
  protected
    method EnumName(aNames: array of String; aOrd: Integer): String;
    method EnumIndex(aNames: array of String; aName: String; aDefault: Integer): Integer;
    method ZoomModeName(aMode: PreviewZoomMode): String;
    method ZoomModeValue(aName: String; aDefault: PreviewZoomMode): PreviewZoomMode;
    method ColorToInfo(aColor: Color): ColorInfo;
    method InfoToColor(aInfo: ColorInfo): Color;
    method FontToInfo(aFont: Font): FontInfo;
    method InfoToFont(aInfo: FontInfo; aDefault: Font): Font;
    method AnchorToStr(aAnchor: Anchor): String;
    method StrToAnchor(aStr: String; aDefault: Anchor): Anchor;
    method AttributeToStr(aAtt: DexiAttribute): String;
    method StrToAttribute(aModel: DexiModel; aStr: String): DexiAttribute;
    method AddElement(aXml: XmlElement; aName, aValue: String);
    method SaveFormatElements(aXml: XmlElement; aFormat, aBase: TreeNodeFormat): Boolean;
    method LoadFormatElements(aXml: XmlElement; aFormat: TreeNodeFormat);
    method SaveFormats(aXml: XmlElement; aFormat, aBase: TreeNodeFormat);
    method LoadFormats(aFormat: TreeNodeFormat; aItems: Dictionary<String, XmlElement>);
    method DefaultCommonFormat(aDrawing: DexiTreeDrawingAlgorithm; aAttributes: List<DexiAttribute>): TreeNodeFormat;
    method SaveAssignedFormats(aXml: XmlElement; aDrawing: DexiTreeDrawingAlgorithm);
    method LoadAssignedFormat(aXml: XmlElement; aDrawing: DexiTreeDrawingAlgorithm);
  public
    method Save(aDrawing: DexiTreeDrawingAlgorithm): XmlElement;
    method Load(aDrawing: DexiTreeDrawingAlgorithm; aXml: XmlElement);
  end;

implementation

{$IFDEF JAVA}
  {$HIDE W0}
{$ENDIF}

{$REGION DexiTreeDrawingAlgorithm}

constructor DexiTreeDrawingAlgorithm(aModel: DexiModel);
require
  aModel <> nil;
begin
  inherited constructor(nil);
  fModel := aModel;
  MakeFormats;
  SetDefaults;
end;

method DexiTreeDrawingAlgorithm.MakeFormats;
begin
  fFormats := new TreeNodeFormat('all',
    Font := SystemFonts.DefaultFont,
    FontBrush := new BrushData(Color.Black),
    LinePen := new PenData(Color.Black),
    SecondaryPen := new PenData(Color.Red),
    NodePen := new PenData(Color.Black),
    NodeBrush := new BrushData(Color.White));
  var lBasic := fFormats.AddChild('basic');
  var lAggregate := fFormats.AddChild('aggregate');
  fFormats.AddChild('link');
  lBasic.AddChild('discrete');
  lBasic.AddChild('continuous');
  lAggregate.AddChild('root');
  lAggregate.AddChild('pruned');
end;

method DexiTreeDrawingAlgorithm.SetDefaults;
begin
  VirtualRoot := true;
  Border := new ImgBorder(5, 5, 5, 5);
  LevelSeparation := 50;
  MinLevelSeparation := 10;
  NodeSeparation := 10;
  AlignLevels := true;
  AlignParents := TreeAlignParents.Subtree;
  DrawMethod := TreeDrawMethod.Walker;
  XStretch := 1.0;
  YStretch := 1.0;
  XOffset := 0;
  YOffset := 0;
  DrawDAG := false;
  // Remaining settings that can be changed in CtrlFormTree; repeated here so that
  // SetDefaults (and Reset) restores all of them
  Orientation := TreeOrientation.TopDown;
  AlignTerminals := false;
  XMirror := false;
  RouteAdjacent := false;
  SecondaryConnectors := SecondaryConnectorMode.Center;
  ConnectorSpacing := -1.0;
  CrossingWeight := -1.0;
  SecondarySeparation := -1.0;
  BackgroundColor := Color.White;
  ZoomMode := PreviewZoomMode.FullPage;
  Zoom := 1.0;
end;

method DexiTreeDrawingAlgorithm.Reset;
// Restores all settings and formats to defaults; clears pruned, selected and assigned attributes
begin
  fPrunedAttributes.RemoveAll;
  fSelectedAttributes.RemoveAll;
  fAssignedFormats.RemoveAll;
  MakeFormats;
  SetDefaults;
end;

method DexiTreeDrawingAlgorithm.DefaultClass(aAttribute: DexiAttribute): String;
begin
  if aAttribute = nil then
    exit nil;
  var lIsRoot := aAttribute.IsRoot or (VirtualRoot and DexiAttribute.AttributeIsRoot(aAttribute.Parent));
  result :=
    if lIsRoot then 'root'
    else if aAttribute.IsLinked then 'link'
    else if aAttribute.IsAggregate then
      if fPrunedAttributes.Contains(aAttribute) then 'pruned'
      else 'aggregate'
    else if aAttribute.IsBasic then
      if aAttribute.Scale = nil then 'basic'
      else if aAttribute.Scale.IsContinuous then 'continuous'
      else 'discrete'
    else 'all';
end;

method DexiTreeDrawingAlgorithm.AssignedClass(aAttribute: DexiAttribute): String;
begin
  result :=
    if fAssignedFormats.ContainsKey(aAttribute) then fAssignedFormats[aAttribute].FormatClass
    else DefaultClass(aAttribute);
end;

method DexiTreeDrawingAlgorithm.DefaultFormat(aAttribute: DexiAttribute): TreeNodeFormat;
begin
  var lFormat := fFormats.Find(DefaultClass(aAttribute));
  result :=
    if lFormat = nil then fFormats
    else lFormat;
end;

method DexiTreeDrawingAlgorithm.AssignedFormat(aAttribute: DexiAttribute): TreeNodeFormat;
begin
  result :=
    if fAssignedFormats.ContainsKey(aAttribute) then fAssignedFormats[aAttribute]
    else DefaultFormat(aAttribute);
end;

method DexiTreeDrawingAlgorithm.CommonFormat(aAttributes: List<DexiAttribute>): TreeNodeFormat;

  method CommonPath(aMain, aPath: List<TreeNodeFormat>);
  begin
    var lCommonLength := 0;
    for x := 0 to Math.Min(aMain.Count, aPath.Count) - 1 do
      if aMain[x] = aPath[x] then
        inc(lCommonLength)
      else
        break;
    for x := aMain.Count - 1 downto lCommonLength do
      aMain.RemoveAt(x);
  end;

begin
  result := fFormats;
  if (aAttributes = nil) or (aAttributes.Count = 0) then
    exit;
  var lAssignedFormats := new List<TreeNodeFormat>;
  var lDefaultFormats := new List<TreeNodeFormat>;
  for each lAtt in aAttributes do
    begin
      var lFmt := AssignedFormat(lAtt);
      if not lAssignedFormats.Contains(lFmt) then
        lAssignedFormats.Add(lFmt);
      lFmt := DefaultFormat(lAtt);
      if not lDefaultFormats.Contains(lFmt) then
        lDefaultFormats.Add(lFmt);
    end;
  if lAssignedFormats.Count = 1 then
    exit lAssignedFormats[0];
  if lDefaultFormats.Count = 1 then
    exit lDefaultFormats[0];
  var lPath := lDefaultFormats[0].ParentPath;
  for i := 1 to lDefaultFormats.Count - 1 do
    begin
      var lFmt := lDefaultFormats[i];
      var lFmtPath := lFmt.ParentPath;
      CommonPath(lPath, lFmtPath);
    end;
  result := lPath.Last;
end;

method DexiTreeDrawingAlgorithm.Cleanup;
begin
  if fModel = nil then
    begin
      fPrunedAttributes.RemoveAll;
      fAssignedFormats.RemoveAll;
      exit;
    end;
  var lAttributes := fModel.Root.CollectInputs(false);
  var lToRemove := new List<DexiAttribute>;
  for each lAtt in fPrunedAttributes do
    if not lAttributes.Contains(lAtt) then
      lToRemove.Add(lAtt);
  for each lAtt in lToRemove do
    fPrunedAttributes.Remove(lAtt);
  lToRemove.RemoveAll;
  for each lAtt in fAssignedFormats.Keys do
    if not lAttributes.Contains(lAtt) then
      lToRemove.Add(lAtt);
  for each lAtt in lToRemove do
    fAssignedFormats.Remove(lAtt);
end;

method DexiTreeDrawingAlgorithm.Representative(aAttribute: DexiAttribute): DexiAttribute;
// The attribute that represents aAttribute in a DAG drawing: aAttribute itself if it is not linked;
// otherwise the end of its Link chain. Guarded against missing or circular links.
begin
  result := aAttribute;
  var lSteps := 0;
  while (result <> nil) and result.IsLinked and (result.Link <> nil) and (result.Link <> aAttribute) and (lSteps < 100) do
    begin
      result := result.Link;
      inc(lSteps);
    end;
end;

method DexiTreeDrawingAlgorithm.PrepareLinks;
// Builds fLinkedFrom: for each representative, the list of linked attributes glued to it,
// in model order (the order of fModel.Root.CollectInputs)
begin
  fLinkedFrom.RemoveAll;
  if fModel = nil then
    exit;
  for each lAtt in fModel.Root.CollectInputs(false) do
    begin
      var lRep := Representative(lAtt);
      if (lRep = nil) or (lRep = lAtt) then
        continue;
      if not fLinkedFrom.ContainsKey(lRep) then
        fLinkedFrom.Add(lRep, new List<DexiAttribute>);
      fLinkedFrom[lRep].Add(lAtt);
    end;
end;

method DexiTreeDrawingAlgorithm.AttributeInputs(aAttribute: DexiAttribute): List<DexiAttribute>;
// DAG hook: inputs of representative aAttribute, in model order (this determines the order of
// children). Linked inputs are replaced by their representatives.
// Note: inputs of linked attributes themselves are not used; the representative's inputs are.
begin
  result := new List<DexiAttribute>;
  if aAttribute = nil then
    exit;
  for i := 0 to aAttribute.InpCount - 1 do
    begin
      var lInp := Representative(aAttribute.Inputs[i]);
      if (lInp <> nil) and (lInp <> aAttribute) and not result.Contains(lInp) then
        result.Add(lInp);
    end;
end;

method DexiTreeDrawingAlgorithm.AttributeOutputs(aAttribute: DexiAttribute): List<DexiAttribute>;
// DAG hook: all outputs of representative aAttribute, in this order: its own parent first,
// followed by the parents of all linked attributes glued to it (in model order)

  method AddOutput(aOutput: DexiAttribute; aList: List<DexiAttribute>);
  begin
    var lOut := Representative(aOutput);
    if (lOut <> nil) and (lOut <> aAttribute) and not aList.Contains(lOut) then
      aList.Add(lOut);
  end;

begin
  result := new List<DexiAttribute>;
  if aAttribute = nil then
    exit;
  AddOutput(aAttribute.Parent, result);
  if fLinkedFrom.ContainsKey(aAttribute) then
    for each lLinked in fLinkedFrom[aAttribute] do
      AddOutput(lLinked.Parent, result);
end;

method DexiTreeDrawingAlgorithm.AttributeParent(aAttribute: DexiAttribute): DexiAttribute;
// DAG hook: the parent of representative aAttribute, i.e., the parent in its own (Link's) tree position
begin
  result :=
    if aAttribute = nil then nil
    else Representative(aAttribute.Parent);
end;

method DexiTreeDrawingAlgorithm.MakeTreeNodes;

  method CreateTree(aAtt: DexiAttribute; aNode: TreeDrawNode);
  begin
    if fPrunedAttributes.Contains(aAtt) then
      exit;
    for i := 0 to aAtt.InpCount - 1 do
      begin
        var lInp := aAtt.Inputs[i];
        var lNode := new DexiTreeDrawNode(lInp);
        aNode.AddChild(lNode);
        CreateTree(lInp, lNode);
      end;
   end;

begin
  Root := new DexiTreeDrawNode(fModel.Root);
  CreateTree(fModel.Root, Root);
end;

method DexiTreeDrawingAlgorithm.MakeDagNodes;
// Creates one node per visible attribute.
// Visibility: an attribute is visible if it is reachable from the root along inputs of
// visible, non-pruned attributes (a pruned attribute is visible, but its inputs are not expanded).
// Tree parent: AttributeParent if it is visible and not pruned; otherwise (for this drawing only)
// the first visible, non-pruned output in AttributeOutputs order.
// Children of each node are added in the order of AttributeInputs, which is never changed.
// All other visible outputs become secondary outputs, in AttributeOutputs order.
var
  lRootAtt: DexiAttribute;
  lAtts: List<DexiAttribute>;                                // visible attributes, in discovery order
  lDiscoverer: Dictionary<DexiAttribute, DexiAttribute>;     // visible attribute -> attribute it was discovered from
  lParents: Dictionary<DexiAttribute, DexiAttribute>;        // visible non-root attribute -> effective tree parent
  lNodes: Dictionary<DexiAttribute, DexiTreeDrawNode>;

  method IsExpanded(aAtt: DexiAttribute): Boolean;
  begin
    result := (aAtt <> nil) and lDiscoverer.ContainsKey(aAtt) and not fPrunedAttributes.Contains(aAtt);
  end;

  method CanBeParent(aParent, aAtt: DexiAttribute): Boolean;
  begin
    result := IsExpanded(aParent) and AttributeInputs(aParent).Contains(aAtt);
  end;

  method MakeChildren(aAtt: DexiAttribute; aNode: TreeDrawNode);
  begin
    if fPrunedAttributes.Contains(aAtt) then
      exit;
    for each lInp in AttributeInputs(aAtt) do
      if lParents.ContainsKey(lInp) and (lParents[lInp] = aAtt) then
        begin
          var lNode := lNodes[lInp];
          if lNode.Parent = nil then // safety: add each node only once
            begin
              aNode.AddChild(lNode);
              MakeChildren(lInp, lNode);
            end;
        end;
  end;

begin
  // All dictionaries below are keyed by representatives only (never by linked attributes),
  // because AttributeInputs/Outputs/Parent return representatives only.
  PrepareLinks;
  lRootAtt := Representative(fModel.Root);

  // 1. Visible attributes: breadth-first from the root, expanding inputs of non-pruned attributes.
  //    lAtts collects them in discovery order; lDiscoverer remembers through which attribute
  //    each was found (also serves as the "is visible" set).
  lAtts := new List<DexiAttribute>;
  lDiscoverer := new Dictionary<DexiAttribute, DexiAttribute>;
  lDiscoverer.Add(lRootAtt, nil);
  lAtts.Add(lRootAtt);
  var q := 0;
  while q < lAtts.Count do
    begin
      var lAtt := lAtts[q];
      inc(q);
      if not fPrunedAttributes.Contains(lAtt) then
        for each lInp in AttributeInputs(lAtt) do
          if (lInp <> nil) and not lDiscoverer.ContainsKey(lInp) then
            begin
              lDiscoverer.Add(lInp, lAtt);
              lAtts.Add(lInp);
            end;
    end;

  // 2. Effective tree parent of each visible attribute (except root): normally AttributeParent;
  //    if that one cannot show this attribute as a child (hidden or pruned), the first output that
  //    can; as a last resort, the attribute through which this one was discovered.
  lParents := new Dictionary<DexiAttribute, DexiAttribute>;
  for each lAtt in lAtts do
    if lAtt <> lRootAtt then
      begin
        var lParent := AttributeParent(lAtt);
        if not CanBeParent(lParent, lAtt) then
          begin
            lParent := nil;
            for each lOut in AttributeOutputs(lAtt) do
              if CanBeParent(lOut, lAtt) then
                begin
                  lParent := lOut;
                  break;
                end;
            if lParent = nil then
              lParent := lDiscoverer[lAtt];
          end;
        lParents.Add(lAtt, lParent);
      end;

  // 3. One node per visible attribute; then build the tree top-down: the children of each
  //    attribute are those of its inputs whose effective parent it is, in input order.
  lNodes := new Dictionary<DexiAttribute, DexiTreeDrawNode>;
  for each lAtt in lAtts do
    lNodes.Add(lAtt, new DexiTreeDrawNode(lAtt));
  Root := lNodes[lRootAtt];
  MakeChildren(lRootAtt, Root);

  // 4. Secondary edges: every other visible output of each attribute.
  for each lAtt in lAtts do
    begin
      var lNode := lNodes[lAtt];
      if (lAtt = lRootAtt) or (lNode.Parent = nil) then
        continue;
      for each lOut in AttributeOutputs(lAtt) do
        if (lOut <> nil) and (lOut <> lParents[lAtt]) and lNodes.ContainsKey(lOut) then
          begin
            var lOutNode := lNodes[lOut];
            if (lOutNode = Root) or (lOutNode.Parent <> nil) then
              if lNode.OutputIndex(lOutNode) < 0 then
                lNode.AddSecondary(lOutNode);
          end;
    end;
end;

method DexiTreeDrawingAlgorithm.MakeNodes;
require
  fModel <> nil;
begin
  Cleanup;
  if DrawDAG then
    MakeDagNodes
  else
    MakeTreeNodes;
end;

method DexiTreeDrawingAlgorithm.Restructure;
begin
  MakeNodes;
end;

{$ENDREGION}

{$REGION DexiTreeDrawNode}

constructor DexiTreeDrawNode(aAttribute: DexiAttribute);
require
  aAttribute <> nil;
begin
  inherited constructor (aAttribute.Name);
  fAttribute := aAttribute;
end;

method DexiTreeDrawNode.GetDexiDrawingAlgorithm: DexiTreeDrawingAlgorithm;
begin
  result := GetWinDrawingAlgorithm as DexiTreeDrawingAlgorithm;
end;

method DexiTreeDrawNode.GetNodeClass: String;
begin
  result := DrawingAlgorithm.AssignedClass(self.fAttribute);
end;

method DexiTreeDrawNode.SetNodeClass(aClass: String);
begin
  if String.IsNullOrEmpty(aClass) then
    begin
      NodeFormat := nil;
      exit;
    end;
  var lOldFormat := NodeFormat;
  var lClsFormat := DrawingAlgorithm.Formats.Find(aClass);
  if (lOldFormat <> nil) and (lOldFormat = lClsFormat) then
    exit;
  var lNewFormat :=
    if lClsFormat <> nil then lClsFormat
    else new TreeNodeFormat(aClass, lOldFormat);
  NodeFormat := lNewFormat;
end;

method DexiTreeDrawNode.GetNodeFormat: TreeNodeFormat;
begin
  result := DrawingAlgorithm.AssignedFormat(self.fAttribute);
end;

method DexiTreeDrawNode.SetNodeFormat(aFormat: TreeNodeFormat);
begin
  if DrawingAlgorithm.AssignedFormats.ContainsKey(fAttribute) then
    if aFormat = nil then
      DrawingAlgorithm.AssignedFormats.Remove(fAttribute)
    else
      DrawingAlgorithm.AssignedFormats[fAttribute] := aFormat
  else if aFormat <> nil then
    DrawingAlgorithm.AssignedFormats.Add(fAttribute, aFormat);
end;

method DexiTreeDrawNode.GetIsSelected: Boolean;
begin
  result := DrawingAlgorithm.SelectedAttributes.Contains(fAttribute);
end;

{$ENDREGION}

{$REGION Helpers}

method DexiTreeDrawXml.EnumName(aNames: array of String; aOrd: Integer): String;
begin
  result :=
    if 0 <= aOrd < length(aNames) then aNames[aOrd]
    else Utils.IntToStr(aOrd);
end;

method DexiTreeDrawXml.EnumIndex(aNames: array of String; aName: String; aDefault: Integer): Integer;
begin
  result := aDefault;
  for i := 0 to length(aNames) - 1 do
    if aNames[i] = aName then
      exit i;
end;

method DexiTreeDrawXml.ZoomModeName(aMode: PreviewZoomMode): String;
begin
  result :=
    case aMode of
      PreviewZoomMode.ActualSize: 'ActualSize';
      PreviewZoomMode.PageWidth:  'PageWidth';
      PreviewZoomMode.Custom:     'Custom';
      else 'FullPage';
    end;
end;

method DexiTreeDrawXml.ZoomModeValue(aName: String; aDefault: PreviewZoomMode): PreviewZoomMode;
begin
  result :=
    case aName of
      'ActualSize': PreviewZoomMode.ActualSize;
      'FullPage':   PreviewZoomMode.FullPage;
      'PageWidth':  PreviewZoomMode.PageWidth;
      'Custom':     PreviewZoomMode.Custom;
      else aDefault;
    end;
end;

method DexiTreeDrawXml.ColorToInfo(aColor: Color): ColorInfo;
begin
  result := new ColorInfo(aColor.A, aColor.R, aColor.G, aColor.B);
end;

method DexiTreeDrawXml.InfoToColor(aInfo: ColorInfo): Color;
begin
  result := Color.FromArgb(aInfo.Alpha, aInfo.Red, aInfo.Green, aInfo.Blue);
end;

method DexiTreeDrawXml.FontToInfo(aFont: Font): FontInfo;
begin
  result :=
    if aFont = nil then nil
    else new FontInfo(aFont.Name, aFont.SizeInPoints, FontInfo.StyleString(aFont.Bold, aFont.Italic, aFont.Underline));
end;

method DexiTreeDrawXml.InfoToFont(aInfo: FontInfo; aDefault: Font): Font;
begin
  if (aInfo = nil) or String.IsNullOrEmpty(aInfo.Name) or (aInfo.Size <= 0) then
    exit aDefault;
  var lStyle := FontStyle.Regular;
  if aInfo.Bold then
    lStyle := lStyle or FontStyle.Bold;
  if aInfo.Italic then
    lStyle := lStyle or FontStyle.Italic;
  if aInfo.Underline then
    lStyle := lStyle or FontStyle.Underline;
  result := new Font(aInfo.Name, Single(aInfo.Size), lStyle);
end;

method DexiTreeDrawXml.AnchorToStr(aAnchor: Anchor): String;
// 'X;Y', each followed by '%' when its unit is Percent, e.g. '50%;0%' or '10;10'

  method Coord(aValue: Integer; aUnit: AnchorUnit): String;
  begin
    result := Utils.IntToStr(aValue);
    if aUnit = AnchorUnit.Percent then
      result := result + '%';
  end;

begin
  result :=
    if aAnchor = nil then ''
    else Coord(aAnchor.X, aAnchor.UnitX) + ';' + Coord(aAnchor.Y, aAnchor.UnitY);
end;

method DexiTreeDrawXml.StrToAnchor(aStr: String; aDefault: Anchor): Anchor;

  method ParseCoord(aCoord: String; out aValue: Integer; out aUnit: AnchorUnit);
  begin
    aCoord := aCoord.Trim;
    aUnit := AnchorUnit.Pixel;
    if aCoord.EndsWith('%') then
      begin
        aUnit := AnchorUnit.Percent;
        aCoord := aCoord.Substring(0, aCoord.Length - 1);
      end;
    aValue := Utils.StrToInt(aCoord);
  end;

begin
  var lParts := aStr.Split(';');
  if length(lParts) <> 2 then
    exit aDefault;
  var lX: Integer;
  var lY: Integer;
  var lUnitX: AnchorUnit;
  var lUnitY: AnchorUnit;
  ParseCoord(lParts[0], out lX, out lUnitX);
  ParseCoord(lParts[1], out lY, out lUnitY);
  result := new Anchor(lX, lUnitX, lY, lUnitY);
end;

method DexiTreeDrawXml.AttributeToStr(aAtt: DexiAttribute): String;
begin
  result := Utils.IntArrayToStr(aAtt.ParentIndices);
end;

method DexiTreeDrawXml.StrToAttribute(aModel: DexiModel; aStr: String): DexiAttribute;
begin
  if aModel = nil then
    exit nil;
  result :=
    if String.IsNullOrEmpty(aStr) then aModel.Root
    else aModel.AttributeByIndices(Utils.StrToIntArray(aStr));
end;

method DexiTreeDrawXml.AddElement(aXml: XmlElement; aName, aValue: String);
begin
  aXml.AddElement(new XmlElement withName(aName) Value(aValue));
end;

{$ENDREGION}

{$REGION Formats}

method DexiTreeDrawXml.SaveFormatElements(aXml: XmlElement; aFormat, aBase: TreeNodeFormat): Boolean;
// Writes the elements of aFormat that differ from aBase; returns true if anything was written
var lAdded: Boolean;

  method Add(aName, aValue: String);
  begin
    AddElement(aXml, aName, aValue);
    lAdded := true;
  end;

  method AddIfDifferent(aName, aValue, aBaseValue: String);
  begin
    if aValue <> aBaseValue then
      Add(aName, aValue);
  end;

begin
  lAdded := false;
  if aFormat.MinWidth <> aBase.MinWidth then
    Add('MINWIDTH', Utils.IntToStr(aFormat.MinWidth));
  if aFormat.MaxWidth <> aBase.MaxWidth then
    Add('MAXWIDTH', Utils.IntToStr(aFormat.MaxWidth));
  if aFormat.MinHeight <> aBase.MinHeight then
    Add('MINHEIGHT', Utils.IntToStr(aFormat.MinHeight));
  if aFormat.MaxHeight <> aBase.MaxHeight then
    Add('MAXHEIGHT', Utils.IntToStr(aFormat.MaxHeight));
  if aFormat.NodeAlign <> aBase.NodeAlign then
    Add('NODEALIGN', EnumName(AlignNames, ord(aFormat.NodeAlign)));
  AddIfDifferent('UPANCHOR', AnchorToStr(aFormat.UpAnchor), AnchorToStr(aBase.UpAnchor));
  AddIfDifferent('DOWNANCHOR', AnchorToStr(aFormat.DownAnchor), AnchorToStr(aBase.DownAnchor));
  if aFormat.Shape <> aBase.Shape then
    Add('SHAPE', EnumName(ShapeNames, ord(aFormat.Shape)));
  AddIfDifferent('ROUNDEDGE', AnchorToStr(aFormat.RoundEdge), AnchorToStr(aBase.RoundEdge));
  AddIfDifferent('LINEPEN', aFormat.LinePen:ToString, aBase.LinePen:ToString);
  AddIfDifferent('SECONDARYPEN', aFormat.SecondaryPen:ToString, aBase.SecondaryPen:ToString);
  AddIfDifferent('NODEPEN', aFormat.NodePen:ToString, aBase.NodePen:ToString);
  AddIfDifferent('NODEBRUSH', aFormat.NodeBrush:ToString, aBase.NodeBrush:ToString);
  AddIfDifferent('FONT', FontToInfo(aFormat.Font):AsString, FontToInfo(aBase.Font):AsString);
  AddIfDifferent('FONTBRUSH', aFormat.FontBrush:ToString, aBase.FontBrush:ToString);
  if not aFormat.TextBorder.EqualTo(aBase.TextBorder) then
    Add('TEXTBORDER', aFormat.TextBorder.AsString);
  if aFormat.TextWrap <> aBase.TextWrap then
    Add('WRAP', Utils.BooleanToStr(aFormat.TextWrap));
  if aFormat.TextClip <> aBase.TextClip then
    Add('CLIP', Utils.BooleanToStr(aFormat.TextClip));
  if aFormat.TextTrim <> aBase.TextTrim then
    Add('TRIM', Utils.IntToStr(aFormat.TextTrim));
  if aFormat.TextXAlign <> aBase.TextXAlign then
    Add('TEXTXALIGN', EnumName(AlignNames, ord(aFormat.TextXAlign)));
  if aFormat.TextYAlign <> aBase.TextYAlign then
    Add('TEXTYALIGN', EnumName(AlignNames, ord(aFormat.TextYAlign)));
  if aFormat.LineSpacing <> aBase.LineSpacing then
    Add('LINESPACING', Utils.FltToStr(aFormat.LineSpacing));
  result := lAdded;
end;

method DexiTreeDrawXml.LoadFormatElements(aXml: XmlElement; aFormat: TreeNodeFormat);
// Applies format elements of aXml to aFormat; the setters propagate each value to aFormat's children
begin
  for each lItem in aXml.Elements do
    case lItem.LocalName of
      'MINWIDTH':     aFormat.MinWidth := Utils.StrToInt(lItem.Value);
      'MAXWIDTH':     aFormat.MaxWidth := Utils.StrToInt(lItem.Value);
      'MINHEIGHT':    aFormat.MinHeight := Utils.StrToInt(lItem.Value);
      'MAXHEIGHT':    aFormat.MaxHeight := Utils.StrToInt(lItem.Value);
      'NODEALIGN':    aFormat.NodeAlign := HorizontalAlignment(EnumIndex(AlignNames, lItem.Value, ord(aFormat.NodeAlign)));
      'UPANCHOR':     aFormat.UpAnchor := StrToAnchor(lItem.Value, aFormat.UpAnchor);
      'DOWNANCHOR':   aFormat.DownAnchor := StrToAnchor(lItem.Value, aFormat.DownAnchor);
      'SHAPE':        aFormat.Shape := ShapeType(EnumIndex(ShapeNames, lItem.Value, ord(aFormat.Shape)));
      'ROUNDEDGE':    aFormat.RoundEdge := StrToAnchor(lItem.Value, aFormat.RoundEdge);
      'LINEPEN':      aFormat.LinePen := PenData.FromString(lItem.Value);
      'SECONDARYPEN': aFormat.SecondaryPen := PenData.FromString(lItem.Value);
      'NODEPEN':      aFormat.NodePen := PenData.FromString(lItem.Value);
      'NODEBRUSH':    aFormat.NodeBrush := BrushData.FromString(lItem.Value);
      'FONT':         aFormat.Font := InfoToFont(new FontInfo(lItem.Value), aFormat.Font);
      'FONTBRUSH':    aFormat.FontBrush := BrushData.FromString(lItem.Value);
      'TEXTBORDER':
        begin
          var lBorder := new ImgBorder(aFormat.TextBorder);
          lBorder.AsString := lItem.Value;
          aFormat.TextBorder := lBorder;
        end;
      'WRAP':         aFormat.TextWrap := Utils.StrToBoolean(lItem.Value);
      'CLIP':         aFormat.TextClip := Utils.StrToBoolean(lItem.Value);
      'TRIM':         aFormat.TextTrim := Utils.StrToInt(lItem.Value);
      'TEXTXALIGN':   aFormat.TextXAlign := HorizontalAlignment(EnumIndex(AlignNames, lItem.Value, ord(aFormat.TextXAlign)));
      'TEXTYALIGN':   aFormat.TextYAlign := HorizontalAlignment(EnumIndex(AlignNames, lItem.Value, ord(aFormat.TextYAlign)));
      'LINESPACING':  aFormat.LineSpacing := Utils.StrToFlt(lItem.Value);
    end;
end;

method DexiTreeDrawXml.SaveFormats(aXml: XmlElement; aFormat, aBase: TreeNodeFormat);
// Writes aFormat (if it differs from aBase) and then, recursively, its children compared with aFormat
begin
  var lItem := new XmlElement withName('FORMAT');
  AddElement(lItem, 'CLASS', aFormat.FormatClass);
  if SaveFormatElements(lItem, aFormat, aBase) then
    aXml.AddElement(lItem);
  for i := 0 to aFormat.ChildCount - 1 do
    SaveFormats(aXml, aFormat.Child[i], aFormat);
end;

method DexiTreeDrawXml.LoadFormats(aFormat: TreeNodeFormat; aItems: Dictionary<String, XmlElement>);
// Applies saved class formats in the order of the format hierarchy: parent first, then children
begin
  if aItems.ContainsKey(aFormat.FormatClass) then
    LoadFormatElements(aItems[aFormat.FormatClass], aFormat);
  for i := 0 to aFormat.ChildCount - 1 do
    LoadFormats(aFormat.Child[i], aItems);
end;

method DexiTreeDrawXml.DefaultCommonFormat(aDrawing: DexiTreeDrawingAlgorithm; aAttributes: List<DexiAttribute>): TreeNodeFormat;
// The deepest class format that is a common ancestor of the default formats of aAttributes
// (as DexiTreeDrawingAlgorithm.CommonFormat, but ignoring assigned formats)
begin
  result := aDrawing.Formats;
  if (aAttributes = nil) or (aAttributes.Count = 0) then
    exit;
  var lPath := aDrawing.DefaultFormat(aAttributes[0]).ParentPath;
  for i := 1 to aAttributes.Count - 1 do
    begin
      var lFmtPath := aDrawing.DefaultFormat(aAttributes[i]).ParentPath;
      var lCommon := 0;
      while (lCommon < lPath.Count) and (lCommon < lFmtPath.Count) and (lPath[lCommon] = lFmtPath[lCommon]) do
        inc(lCommon);
      for x := lPath.Count - 1 downto lCommon do
        lPath.RemoveAt(x);
    end;
  if lPath.Count > 0 then
    result := lPath.Last;
end;

method DexiTreeDrawXml.SaveAssignedFormats(aXml: XmlElement; aDrawing: DexiTreeDrawingAlgorithm);
// One <NODEFORMAT> per distinct format object in AssignedFormats, listing all attributes that share it.
// Attributes are taken in model order, so that the output does not depend on dictionary order.
begin
  if aDrawing.AssignedFormats.Count = 0 then
    exit;
  var lFormats := new List<TreeNodeFormat>;
  var lAttributes := new Dictionary<TreeNodeFormat, List<DexiAttribute>>;
  for each lAtt in aDrawing.Model.Root.CollectInputs(true) do
    if aDrawing.AssignedFormats.ContainsKey(lAtt) then
      begin
        var lFmt := aDrawing.AssignedFormats[lAtt];
        if lFmt = nil then
          continue;
        if not lAttributes.ContainsKey(lFmt) then
          begin
            lFormats.Add(lFmt);
            lAttributes.Add(lFmt, new List<DexiAttribute>);
          end;
        lAttributes[lFmt].Add(lAtt);
      end;
  for each lFmt in lFormats do
    begin
      var lAtts := lAttributes[lFmt];
      var lItem := new XmlElement withName('NODEFORMAT');
      for each lAtt in lAtts do
        AddElement(lItem, 'ATTRIBUTE', AttributeToStr(lAtt));
      if aDrawing.Formats.Find(lFmt) <> nil then
        // a class format from the hierarchy, assigned to these attributes
        AddElement(lItem, 'CLASS', lFmt.FormatClass)
      else
        begin
          // an individually edited format: differences from the common default class format
          var lBase := DefaultCommonFormat(aDrawing, lAtts);
          AddElement(lItem, 'BASE', lBase.FormatClass);
          SaveFormatElements(lItem, lFmt, lBase);
        end;
      aXml.AddElement(lItem);
    end;
end;

method DexiTreeDrawXml.LoadAssignedFormat(aXml: XmlElement; aDrawing: DexiTreeDrawingAlgorithm);
begin
  var lAtts := new List<DexiAttribute>;
  var lClass: String := nil;
  var lBase: String := nil;
  for each lItem in aXml.Elements do
    if lItem.LocalName = 'ATTRIBUTE' then
      begin
        var lAtt := StrToAttribute(aDrawing.Model, lItem.Value);
        if (lAtt <> nil) and not lAtts.Contains(lAtt) then
          lAtts.Add(lAtt);
      end
    else if lItem.LocalName = 'CLASS' then
      lClass := lItem.Value
    else if lItem.LocalName = 'BASE' then
      lBase := lItem.Value;
  if lAtts.Count = 0 then
    exit;
  var lFormat: TreeNodeFormat := nil;
  if lClass <> nil then
    lFormat := aDrawing.Formats.Find(lClass)
  else if lBase <> nil then
    begin
      var lBaseFormat := aDrawing.Formats.Find(lBase);
      if lBaseFormat = nil then
        lBaseFormat := aDrawing.Formats;
      lFormat := new TreeNodeFormat;
      lFormat.Assign(lBaseFormat);
      LoadFormatElements(aXml, lFormat);
    end;
  if lFormat = nil then
    exit;
  for each lAtt in lAtts do
    if aDrawing.AssignedFormats.ContainsKey(lAtt) then
      aDrawing.AssignedFormats[lAtt] := lFormat
    else
      aDrawing.AssignedFormats.Add(lAtt, lFormat);
end;

{$ENDREGION}

{$REGION DexiTreeDrawXml}

method DexiTreeDrawXml.Save(aDrawing: DexiTreeDrawingAlgorithm): XmlElement;
// Returns the <TREEVIEW> element, or nil if all settings are default
var
  lXml: XmlElement;
  lAdded: Boolean;

  method Add(aName, aValue: String);
  begin
    AddElement(lXml, aName, aValue);
    lAdded := true;
  end;

begin
  result := nil;
  if (aDrawing = nil) or (aDrawing.Model = nil) then
    exit;
  var lDef := new DexiTreeDrawingAlgorithm(aDrawing.Model);
  lXml := new XmlElement withName('TREEVIEW');
  lAdded := false;
  if aDrawing.Orientation <> lDef.Orientation then
    Add('ORIENTATION', EnumName(OrientationNames, ord(aDrawing.Orientation)));
  if aDrawing.DrawMethod <> lDef.DrawMethod then
    Add('METHOD', EnumName(DrawMethodNames, ord(aDrawing.DrawMethod)));
  if aDrawing.AlignTerminals <> lDef.AlignTerminals then
    Add('ALIGNTERMINALS', Utils.BooleanToStr(aDrawing.AlignTerminals));
  if aDrawing.XStretch <> lDef.XStretch then
    Add('XSTRETCH', Utils.FltToStr(aDrawing.XStretch));
  if aDrawing.YStretch <> lDef.YStretch then
    Add('YSTRETCH', Utils.FltToStr(aDrawing.YStretch));
  if not aDrawing.Border.EqualTo(lDef.Border) then
    Add('BORDER', aDrawing.Border.AsString);
  if aDrawing.NodeSeparation <> lDef.NodeSeparation then
    Add('NODESEPARATION', Utils.FltToStr(aDrawing.NodeSeparation));
  if aDrawing.LevelSeparation <> lDef.LevelSeparation then
    Add('LEVELSEPARATION', Utils.FltToStr(aDrawing.LevelSeparation));
  if aDrawing.MinLevelSeparation <> lDef.MinLevelSeparation then
    Add('MINLEVELSEPARATION', Utils.FltToStr(aDrawing.MinLevelSeparation));
  if aDrawing.AlignLevels <> lDef.AlignLevels then
    Add('ALIGNLEVELS', Utils.BooleanToStr(aDrawing.AlignLevels));
  if aDrawing.AlignParents <> lDef.AlignParents then
    Add('ALIGNPARENTS', EnumName(AlignParentsNames, ord(aDrawing.AlignParents)));
  // XMirror reads inverted for LeftRight and RightLeft (WinTreeDrawingAlgorithm.GetXMirror);
  // the stored value is the one that was set, so that loading it with the setter restores it
  var lMirror := aDrawing.XMirror;
  if (aDrawing.Orientation = TreeOrientation.LeftRight) or (aDrawing.Orientation = TreeOrientation.RightLeft) then
    lMirror := not lMirror;
  if lMirror then
    Add('MIRROR', Utils.BooleanToStr(lMirror));
  if aDrawing.DrawDAG <> lDef.DrawDAG then
    Add('DAG', Utils.BooleanToStr(aDrawing.DrawDAG));
  if aDrawing.RouteAdjacent <> lDef.RouteAdjacent then
    Add('ROUTEADJACENT', Utils.BooleanToStr(aDrawing.RouteAdjacent));
  if aDrawing.SecondaryConnectors <> lDef.SecondaryConnectors then
    Add('CONNECTORS', EnumName(ConnectorNames, ord(aDrawing.SecondaryConnectors)));
  if aDrawing.ConnectorSpacing <> lDef.ConnectorSpacing then
    Add('CONNECTORSPACING', Utils.FltToStr(aDrawing.ConnectorSpacing));
  if aDrawing.CrossingWeight <> lDef.CrossingWeight then
    Add('CROSSINGWEIGHT', Utils.FltToStr(aDrawing.CrossingWeight));
  if aDrawing.SecondarySeparation <> lDef.SecondarySeparation then
    Add('SECONDARYSEPARATION', Utils.FltToStr(aDrawing.SecondarySeparation));
  var lColor := ColorToInfo(aDrawing.BackgroundColor);
  if not lColor.EqualTo(ColorToInfo(lDef.BackgroundColor)) then
    Add('BACKGROUNDCOLOR', lColor.AsString);
  if aDrawing.ZoomMode <> lDef.ZoomMode then
    Add('ZOOMMODE', ZoomModeName(aDrawing.ZoomMode));
  if aDrawing.ZoomMode = PreviewZoomMode.Custom then
    Add('ZOOM', Utils.FltToStr(aDrawing.Zoom));

  if aDrawing.PrunedAttributes.Count > 0 then
    begin
      var lPruned := new XmlElement withName('PRUNED');
      for each lAtt in aDrawing.PrunedAttributes do
        AddElement(lPruned, 'ATTRIBUTE', AttributeToStr(lAtt));
      lXml.AddElement(lPruned);
      lAdded := true;
    end;

  var lCount := lXml.Elements.Count;
  SaveFormats(lXml, aDrawing.Formats, lDef.Formats);
  SaveAssignedFormats(lXml, aDrawing);
  if lXml.Elements.Count > lCount then
    lAdded := true;

  if lAdded then
    result := lXml;
end;

method DexiTreeDrawXml.Load(aDrawing: DexiTreeDrawingAlgorithm; aXml: XmlElement);
// Resets aDrawing to defaults and applies the settings from aXml (a <TREEVIEW> element; may be nil).
// The model structure must be fully loaded, so that ParentIndices can be resolved.
begin
  if aDrawing = nil then
    exit;
  aDrawing.Reset;
  if (aXml = nil) or (aDrawing.Model = nil) then
    exit;
  var lFormatItems := new Dictionary<String, XmlElement>;
  var lNodeFormatItems := new List<XmlElement>;
  try
    for each lItem in aXml.Elements do
      case lItem.LocalName of
        'ORIENTATION':
          aDrawing.Orientation := TreeOrientation(EnumIndex(OrientationNames, lItem.Value, ord(aDrawing.Orientation)));
        'METHOD':
          aDrawing.DrawMethod := TreeDrawMethod(EnumIndex(DrawMethodNames, lItem.Value, ord(aDrawing.DrawMethod)));
        'ALIGNTERMINALS':       aDrawing.AlignTerminals := Utils.StrToBoolean(lItem.Value);
        'XSTRETCH':             aDrawing.XStretch := Utils.StrToFlt(lItem.Value);
        'YSTRETCH':             aDrawing.YStretch := Utils.StrToFlt(lItem.Value);
        'BORDER':
          begin
            var lBorder := new ImgBorder(aDrawing.Border);
            lBorder.AsString := lItem.Value;
            aDrawing.Border := lBorder;
          end;
        'NODESEPARATION':       aDrawing.NodeSeparation := Utils.StrToFlt(lItem.Value);
        'LEVELSEPARATION':      aDrawing.LevelSeparation := Utils.StrToFlt(lItem.Value);
        'MINLEVELSEPARATION':   aDrawing.MinLevelSeparation := Utils.StrToFlt(lItem.Value);
        'ALIGNLEVELS':          aDrawing.AlignLevels := Utils.StrToBoolean(lItem.Value);
        'ALIGNPARENTS':
          aDrawing.AlignParents := TreeAlignParents(EnumIndex(AlignParentsNames, lItem.Value, ord(aDrawing.AlignParents)));
        'MIRROR':               aDrawing.XMirror := Utils.StrToBoolean(lItem.Value); // sets the stored (unflipped) value
        'DAG':                  aDrawing.DrawDAG := Utils.StrToBoolean(lItem.Value);
        'ROUTEADJACENT':        aDrawing.RouteAdjacent := Utils.StrToBoolean(lItem.Value);
        'CONNECTORS':
          aDrawing.SecondaryConnectors := SecondaryConnectorMode(EnumIndex(ConnectorNames, lItem.Value, ord(aDrawing.SecondaryConnectors)));
        'CONNECTORSPACING':     aDrawing.ConnectorSpacing := Utils.StrToFlt(lItem.Value);
        'CROSSINGWEIGHT':       aDrawing.CrossingWeight := Utils.StrToFlt(lItem.Value);
        'SECONDARYSEPARATION':  aDrawing.SecondarySeparation := Utils.StrToFlt(lItem.Value);
        'BACKGROUNDCOLOR':      aDrawing.BackgroundColor := InfoToColor(new ColorInfo(lItem.Value));
        'ZOOMMODE':             aDrawing.ZoomMode := ZoomModeValue(lItem.Value, aDrawing.ZoomMode);
        'ZOOM':                 aDrawing.Zoom := Utils.StrToFlt(lItem.Value);
        'PRUNED':
          for each lAttItem in lItem.Elements do
            if lAttItem.LocalName = 'ATTRIBUTE' then
              begin
                var lAtt := StrToAttribute(aDrawing.Model, lAttItem.Value);
                if (lAtt <> nil) and not aDrawing.PrunedAttributes.Contains(lAtt) then
                  aDrawing.PrunedAttributes.Add(lAtt);
              end;
        'FORMAT':
          begin
            var lClass := lItem.FirstElementWithName('CLASS'):Value;
            if not String.IsNullOrEmpty(lClass) then
              lFormatItems[lClass] := lItem;
          end;
        'NODEFORMAT':
          lNodeFormatItems.Add(lItem);
      end;
    // class formats first, in hierarchy order; then attribute formats, which may be based on them
    LoadFormats(aDrawing.Formats, lFormatItems);
    for each lItem in lNodeFormatItems do
      LoadAssignedFormat(lItem, aDrawing);
  except
    on E: Exception do
      begin
        // A damaged <TREEVIEW> element must not prevent opening the model:
        // settings read so far are kept, the rest remain default.
      end;
  end;
end;

{$ENDREGION}

end.
