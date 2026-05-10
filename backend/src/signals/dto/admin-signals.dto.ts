import { ApiProperty, ApiPropertyOptional } from '@nestjs/swagger';
import { 
  IsBoolean, 
  IsEnum, 
  IsNumber, 
  IsOptional, 
  IsString, 
  IsArray, 
  ValidateNested, 
  IsDateString 
} from 'class-validator';
import { Type } from 'class-transformer';

export class AdminActionDto {
  @ApiPropertyOptional({ description: 'Versión actual de la señal para evitar conflictos' })
  @IsOptional()
  @IsNumber()
  expectedVersion?: number;
}

export class TakeProfitDto {
  @ApiProperty({ example: 1 })
  @IsNumber()
  index: number;

  @ApiProperty({ example: 1.2540 })
  @IsNumber()
  price: number;

  @ApiProperty({ example: 50 })
  @IsNumber()
  percentage: number;
}

export class CreateSignalDto {
  @ApiProperty({ example: 'EURUSD' })
  @IsString()
  pair: string;

  @ApiProperty({ enum: ['buy', 'sell'], example: 'buy' })
  @IsEnum(['buy', 'sell'])
  direction: 'buy' | 'sell';

  @ApiProperty({ enum: ['crypto', 'forex', 'stocks', 'indices', 'commodities'], example: 'forex' })
  @IsEnum(['crypto', 'forex', 'stocks', 'indices', 'commodities'])
  market: 'crypto' | 'forex' | 'stocks' | 'indices' | 'commodities';

  @ApiProperty({ example: '1H' })
  @IsString()
  timeframe: string;

  @ApiProperty({ example: 1.0850 })
  @IsNumber()
  entryPrice: number;

  @ApiProperty({ example: 1.0800 })
  @IsNumber()
  stopLoss: number;

  @ApiProperty({ type: [TakeProfitDto] })
  @IsArray()
  @ValidateNested({ each: true })
  @Type(() => TakeProfitDto)
  takeProfits: TakeProfitDto[];

  @ApiProperty({ example: false })
  @IsBoolean()
  isVip: boolean;

  @ApiPropertyOptional({ example: 'Análisis técnico de la entrada...' })
  @IsOptional()
  @IsString()
  analysis?: string;

  @ApiPropertyOptional({ example: 'https://image.url/chart.png' })
  @IsOptional()
  @IsString()
  imageUrl?: string;
}

export class UpdateSignalMetaDto extends AdminActionDto {
  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  analysis?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  imageUrl?: string;

  @ApiPropertyOptional()
  @IsOptional()
  @IsBoolean()
  isVip?: boolean;
}

export class MoveSLToBeDto extends AdminActionDto {
  @ApiProperty()
  @IsBoolean()
  confirm: boolean;

  @ApiProperty()
  @IsBoolean()
  sendNotification: boolean;
}

export class UpdateSLDto extends AdminActionDto {
  @ApiProperty()
  @IsNumber()
  newSl: number;

  @ApiPropertyOptional({ enum: ['rolling_sl', 'risk_management', 'manual'] })
  @IsOptional()
  @IsEnum(['rolling_sl', 'risk_management', 'manual'])
  reason?: 'rolling_sl' | 'risk_management' | 'manual';

  @ApiProperty()
  @IsBoolean()
  sendNotification: boolean;
}

export class UpdateTpPriceDto extends AdminActionDto {
  @ApiProperty()
  @IsNumber()
  tpIndex: number;

  @ApiProperty()
  @IsNumber()
  newPrice: number;

  @ApiProperty()
  @IsNumber()
  newPercentage: number;

  @ApiProperty()
  @IsBoolean()
  sendNotification: boolean;
}

export class AddTpDto extends AdminActionDto {
  @ApiProperty()
  @IsNumber()
  price: number;

  @ApiProperty()
  @IsNumber()
  percentage: number;

  @ApiProperty()
  @IsBoolean()
  sendNotification: boolean;
}

export class RemoveTpDto extends AdminActionDto {
  @ApiProperty()
  @IsNumber()
  tpIndex: number;
}

export class PartialCloseDto extends AdminActionDto {
  @ApiProperty({ enum: [25, 50, 75] })
  @IsNumber()
  percentage: number;

  @ApiProperty()
  @IsNumber()
  closePrice: number;

  @ApiProperty()
  @IsNumber()
  profitPercent: number;

  @ApiProperty()
  @IsBoolean()
  sendNotification: boolean;

  @ApiPropertyOptional()
  @IsOptional()
  @IsString()
  reason?: string;
}

export class MarkTpHitDto {
  @ApiProperty()
  @IsNumber()
  tpIndex: number;

  @ApiProperty()
  @IsNumber()
  hitPrice: number;

  @ApiProperty()
  @IsNumber()
  profitPercent: number;
}

export class CloseSignalDto extends AdminActionDto {
  @ApiProperty({ enum: ['manual', 'expired', 'sl_hit'] })
  @IsEnum(['manual', 'expired', 'sl_hit'])
  reason: 'manual' | 'expired' | 'sl_hit';

  @ApiProperty()
  @IsNumber()
  closedAtPrice: number;

  @ApiPropertyOptional()
  @IsOptional()
  @IsNumber()
  result?: number;
}

export class UpdateUserTierDto {
  @ApiProperty({ enum: ['free', 'vip'] })
  @IsEnum(['free', 'vip'])
  tier: 'free' | 'vip';

  @ApiPropertyOptional()
  @IsOptional()
  @IsDateString()
  expiresAt?: string;
}
