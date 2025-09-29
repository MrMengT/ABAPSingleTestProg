@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'ALV to RAP demo CDS'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity zc_alv2rap_demo_cds
  provider contract transactional_query
  as projection on zi_alv2rap_demo_cds
{
  key PurchaseOrder,
  key PurchaseOrderItem,
      CreationDate,
      CreatedByUser,
      Supplier,
      _supplier.SupplierName       as SupplierName,
      DocumentCurrency,
      PurchasingDocumentItemOrigin,
      Material,
      _material._Text.MaterialName as MaterialName : localized,
      @Semantics.quantity.unitOfMeasure: 'PurchaseOrderQuantityUnit'
      OrderQuantity,
      PurchaseOrderQuantityUnit,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      NetPriceAmount,
      NetPriceQuantity,
      @Semantics.amount.currencyCode: 'DocumentCurrency'
      NetAmount,
      /* Associations */
      _material,
      _supplier
}
