@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ALV to RAP demo CDS'
@Metadata.ignorePropagatedAnnotations: true
define root view entity zi_alv2rap_demo_cds
  as select from I_PurchaseOrderAPI01     as head
    inner join   I_PurchaseOrderItemAPI01 as _item on head.PurchaseOrder = _item.PurchaseOrder
  association [0..1] to I_Supplier   as _supplier on $projection.Supplier = _supplier.Supplier
  association [0..1] to I_MaterialVH as _material on $projection.Material = _material.Material
{
  key head.PurchaseOrder,
  key _item.PurchaseOrderItem,
      head.CreationDate,
      head.CreatedByUser,
      head.Supplier,
      head.DocumentCurrency,
      _item.PurchasingDocumentItemOrigin,
      _item.Material,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      _item.OrderQuantity,
      _item.PurchaseOrderQuantityUnit,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      _item.NetPriceAmount,
      _item.NetPriceQuantity,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      _item.NetAmount,
      _supplier,
      _material
}
